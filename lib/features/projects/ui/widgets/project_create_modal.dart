import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/agents/service/project_creation.dart';
import 'package:lotti/features/categories/ui/widgets/category_picker_sheet.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_modal_action_bar.dart';
import 'package:lotti/features/design_system/components/calendar_pickers/design_system_date_picker_modal.dart';
import 'package:lotti/features/design_system/components/dividers/design_system_divider.dart';
import 'package:lotti/features/design_system/components/inputs/design_system_text_input.dart';
import 'package:lotti/features/design_system/components/selection/design_system_selection_row.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/design_system/components/toasts/toast_messenger.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/keyboard/domain/app_command.dart';
import 'package:lotti/features/keyboard/domain/app_command_handler.dart';
import 'package:lotti/features/keyboard/ui/app_command_scope.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/logic/repositories/project_repository.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/services/entities_cache_service.dart';
import 'package:lotti/utils/color.dart';
import 'package:lotti/widgets/category_icon_data.dart';
import 'package:lotti/widgets/modal/modal_utils.dart';
import 'package:material_ui/material_ui.dart';

/// Opens the responsive project-creation overlay.
///
/// Reuses [ModalUtils.showSinglePageModal], which renders a draggable bottom
/// sheet on narrow (mobile) layouts and a centered dialog on wide (desktop)
/// ones — the switch happens automatically at the modal page breakpoint, so
/// callers do not branch on platform or screen size themselves.
///
/// Resolves to the freshly created [ProjectEntry] when a project is saved, or
/// `null` when the overlay is dismissed (Cancel, the close button, the scrim,
/// or back). [categoryId] preselects a category for the new project;
/// [initialTitle] fills the title, for words the user said elsewhere.
Future<ProjectEntry?> showProjectCreateModal({
  required BuildContext context,
  String? categoryId,
  String? initialTitle,
}) {
  return ModalUtils.showSinglePageModal<ProjectEntry>(
    context: context,
    title: context.messages.projectCreateTitle,
    builder: (modalContext) => ProjectCreateForm(
      categoryId: categoryId,
      initialTitle: initialTitle,
    ),
  );
}

/// The project-creation form rendered inside [showProjectCreateModal].
///
/// Collects a title, optional category, and optional target date, then persists
/// the project through [ProjectRepository] and provisions a project agent when a
/// matching template exists. On success it pops the enclosing modal with the
/// created [ProjectEntry]; on failure it surfaces a toast and stays open.
class ProjectCreateForm extends ConsumerStatefulWidget {
  const new({
    this.categoryId,
    this.initialTitle,
    super.key,
  });

  final String? categoryId;

  /// The title the form starts with — words the user said elsewhere.
  final String? initialTitle;

  @override
  ConsumerState<ProjectCreateForm> createState() => _ProjectCreateFormState();
}

class _ProjectCreateFormState extends ConsumerState<ProjectCreateForm> {
  late final TextEditingController _titleController;
  DateTime? _targetDate;
  String? _categoryId;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.initialTitle);
    _categoryId = widget.categoryId;
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _handleCreate() async {
    if (_isSaving) return;

    final title = _titleController.text.trim();
    if (title.isEmpty) {
      context.showToast(
        tone: DesignSystemToastTone.error,
        title: context.messages.projectTitleRequired,
      );
      return;
    }

    setState(() => _isSaving = true);

    final logger = ref.read(domainLoggerProvider);

    try {
      final created = await createProjectWithAgent(
        ref,
        title: title,
        categoryId: _categoryId,
        targetDate: _targetDate,
      );

      if (created != null) {
        // The created project is returned to the caller, which decides the
        // follow-up: the Projects page opens it (`createProjectAndOpen`).
        //
        // Guard on `mounted`: if the user dismissed the modal while the create
        // was in-flight, the agent was still provisioned above, but popping a
        // stale navigator could close an unrelated route — so skip it.
        if (mounted) {
          Navigator.of(context).pop(created);
        }
      } else if (mounted) {
        context.showToast(
          tone: DesignSystemToastTone.error,
          title: context.messages.projectErrorCreateFailed,
        );
      }
    } catch (e, s) {
      logger.error(
        LogDomain.tasks,
        e,
        stackTrace: s,
        subDomain: 'ProjectCreateForm',
        message: 'Failed to create project',
      );
      if (mounted) {
        context.showToast(
          tone: DesignSystemToastTone.error,
          title: context.messages.projectErrorCreateFailed,
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _pickTargetDate() async {
    final today = DateTime.now();
    final baseDate = DateTime(today.year, today.month, today.day);
    final result = await showDesignSystemDatePicker(
      context: context,
      title: context.messages.projectTargetDateLabel,
      initialDate: _targetDate ?? baseDate,
      firstDate: baseDate,
      lastDate: DateTime(baseDate.year + 5, baseDate.month, baseDate.day),
      allowClear: _targetDate != null,
    );
    if (!mounted || result == null) return;
    setState(() => _targetDate = result.cleared ? null : result.date);
  }

  Future<void> _pickCategory() async {
    final result = await showCategoryPicker(
      context: context,
      title: context.messages.habitCategoryLabel,
      currentCategoryId: _categoryId,
    );
    if (!mounted || result == null) return;
    setState(() => _categoryId = result.categoryOrNull?.id);
  }

  @override
  Widget build(BuildContext context) {
    final messages = context.messages;
    final tokens = context.designTokens;
    final category = getIt<EntitiesCacheService>().getCategoryById(_categoryId);
    final categoryColor = colorFromCssHex(
      category?.color ?? defaultCategoryColorHex,
    );
    final targetDateLabel = _targetDate == null
        ? messages.projectTargetDateLabel
        : MaterialLocalizations.of(context).formatMediumDate(_targetDate!);

    return AppCommandScope(
      handlers: {
        AppCommandId.save: AppCommandHandler(
          isEnabled: () => !_isSaving,
          invoke: (_) => _handleCreate(),
        ),
      },
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * modalMaxHeightFraction,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DesignSystemTextInput(
                      controller: _titleController,
                      label: messages.projectTitleLabel,
                      leadingIcon: LottiIcons.folder,
                      autofocus: true,
                      textCapitalization: TextCapitalization.sentences,
                      enabled: !_isSaving,
                    ),
                    SizedBox(height: tokens.spacing.step4),
                    const DesignSystemDivider(),
                    DesignSystemSelectionRow(
                      title: messages.habitCategoryLabel,
                      subtitle:
                          category?.name ??
                          messages.taskCategoryUnassignedLabel,
                      type: DesignSystemSelectionRowType.navigation,
                      leading: Icon(
                        category?.icon?.iconData ?? LottiIcons.folder,
                        color: categoryColor,
                      ),
                      onTap: _isSaving ? null : _pickCategory,
                    ),
                    const DesignSystemDivider(),
                    DesignSystemSelectionRow(
                      title: messages.projectTargetDateLabel,
                      subtitle: targetDateLabel,
                      type: DesignSystemSelectionRowType.navigation,
                      leading: Icon(
                        LottiIcons.today,
                        color: tokens.colors.text.mediumEmphasis,
                      ),
                      onTap: _isSaving ? null : _pickTargetDate,
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: tokens.spacing.step6),
            DesignSystemModalActionBar(
              layout: DesignSystemModalActionBarLayout.compactPrimary,
              secondary: [
                DesignSystemButton(
                  label: messages.cancelButton,
                  variant: DesignSystemButtonVariant.secondary,
                  onPressed: _isSaving
                      ? null
                      : () => Navigator.of(context).pop(),
                ),
              ],
              primary: DesignSystemButton(
                label: messages.createButton,
                fullWidth: true,
                onPressed: _isSaving ? null : _handleCreate,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
