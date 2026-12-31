import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/category_icon/category_icon.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/features/categories/repository/categories_repository.dart';
import 'package:lotti/features/categories/ui/widgets/category_icon_picker.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/design_system/components/toasts/toast_messenger.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/utils/color.dart';
import 'package:lotti/widgets/category_icon_data.dart';
import 'package:lotti/widgets/settings/settings_color_picker_field.dart';
import 'package:material_ui/material_ui.dart';

class CategoryCreateModal extends ConsumerStatefulWidget {
  const new({
    required this.onCategoryCreated,
    required this.onCancel,
    required this.initialName,
    this.initialColor,
    this.initialIcon,
    super.key,
  });

  /// Takes the created category and closes the form.
  final void Function(CategoryDefinition) onCategoryCreated;

  /// Closes the form without a category.
  final VoidCallback onCancel;
  final String initialName;
  final String? initialColor;
  final CategoryIcon? initialIcon;

  @override
  ConsumerState<CategoryCreateModal> createState() =>
      _CategoryCreateModalState();
}

class _CategoryCreateModalState extends ConsumerState<CategoryCreateModal> {
  late TextEditingController _nameController;
  late Color _pickerColor;
  CategoryIcon? _selectedIcon;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
    _pickerColor = widget.initialColor != null
        ? colorFromCssHex(widget.initialColor)
        : Colors.red;
    _selectedIcon = widget.initialIcon;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxHeight:
            MediaQuery.of(context).size.height *
            CategoryIconConstants.modalMaxHeightRatio,
      ),
      padding: const EdgeInsets.all(CategoryIconConstants.sectionSpacing),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  TextField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      labelText: context.messages.habitCategoryLabel,
                    ),
                  ),
                  const SizedBox(height: CategoryIconConstants.sectionSpacing),
                  SettingsColorPickerField(
                    label: context.messages.colorLabel,
                    color: _pickerColor,
                    onColorChanged: (color) =>
                        setState(() => _pickerColor = color),
                  ),
                  const SizedBox(height: CategoryIconConstants.sectionSpacing),
                  _buildIconPicker(),
                  const SizedBox(height: CategoryIconConstants.sectionSpacing),
                ],
              ),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              DesignSystemButton(
                label: context.messages.cancelButton,
                variant: DesignSystemButtonVariant.secondary,
                onPressed: widget.onCancel,
              ),
              const SizedBox(width: CategoryIconConstants.smallSectionSpacing),
              DesignSystemButton(
                onPressed: () async {
                  final messages = context.messages;
                  final logger = ref.read(domainLoggerProvider);

                  final categoryName = _nameController.text.trim();

                  if (categoryName.isEmpty) {
                    context.showToast(
                      tone: DesignSystemToastTone.error,
                      title: messages.categoryNameRequired,
                    );
                    return;
                  }

                  try {
                    final repository = ref.read(categoryRepositoryProvider);
                    final category = await repository.createCategory(
                      name: categoryName,
                      color: colorToCssHex(_pickerColor),
                      icon: _selectedIcon,
                    );
                    widget.onCategoryCreated(category);
                  } catch (e, s) {
                    logger.error(
                      LogDomain.general,
                      e,
                      stackTrace: s,
                      subDomain: 'CategoryCreateModal',
                      message: 'Error creating category',
                    );

                    if (!context.mounted) return;
                    context.showToast(
                      tone: DesignSystemToastTone.error,
                      title: messages.categoryCreationError,
                    );
                  }
                },
                label: context.messages.saveLabel,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildIconPicker() {
    final iconDisplayName =
        _selectedIcon?.displayName ?? context.messages.categoryIconChooseHint;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.messages.categoryIconLabel,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: CategoryIconConstants.smallSectionSpacing),
        InkWell(
          onTap: _showIconPicker,
          borderRadius: BorderRadius.circular(
            CategoryIconConstants.borderRadius,
          ),
          child: Container(
            padding: const EdgeInsets.all(CategoryIconConstants.sectionSpacing),
            decoration: BoxDecoration(
              border: Border.all(color: Theme.of(context).colorScheme.outline),
              borderRadius: BorderRadius.circular(
                CategoryIconConstants.borderRadius,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: CategoryIconConstants.iconPreviewSize,
                  height: CategoryIconConstants.iconPreviewSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: _pickerColor,
                      width: CategoryIconConstants.borderWidth,
                    ),
                  ),
                  child: Center(
                    child: Icon(
                      _selectedIcon?.iconData ?? LottiIcons.category,
                      color: _selectedIcon != null
                          ? _pickerColor
                          : Theme.of(context).colorScheme.onSurfaceVariant,
                      size: CategoryIconConstants.standardIconSize,
                    ),
                  ),
                ),
                const SizedBox(width: CategoryIconConstants.sectionSpacing),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        iconDisplayName,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      // With no icon yet the main line already reads
                      // "Select an icon" — no second instruction.
                      if (_selectedIcon != null)
                        Text(
                          context.messages.categoryIconEditHint,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                    ],
                  ),
                ),
                const Icon(
                  LottiIcons.chevronRight,
                  size: CategoryIconConstants.arrowIconSize,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _showIconPicker() async {
    final result = await showDialog<CategoryIcon>(
      context: context,
      builder: (context) => CategoryIconPicker(
        selectedIcon: _selectedIcon,
      ),
    );

    if (result != null && mounted) {
      setState(() {
        _selectedIcon = result;
      });
    }
  }
}
