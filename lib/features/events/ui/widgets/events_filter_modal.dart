import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/features/design_system/components/task_filters/design_system_filter_modal.dart';
import 'package:lotti/features/design_system/components/task_filters/design_system_filter_selection_modal.dart';
import 'package:lotti/features/design_system/components/task_filters/design_system_filter_shared.dart';
import 'package:lotti/features/design_system/components/task_filters/design_system_task_filter_sheet.dart';
import 'package:lotti/features/design_system/components/task_filters/design_system_task_filter_sheet_state.dart';
import 'package:lotti/features/design_system/theme/icon_tokens.dart';
import 'package:lotti/features/events/state/events_controller.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/themes/event_status_colors.dart';
import 'package:lotti/utils/color.dart';
import 'package:lotti/widgets/category_icon_data.dart';
import 'package:material_ui/material_ui.dart';

/// Opens the Events filter on top of the shared design-system filter sheet —
/// the same adaptive modal, status and category pages and Clear/Apply footer
/// the Tasks and Projects tabs use.
///
/// Hands what was applied to [onApplied], without a query, which the sheet does
/// not own. Dismissing the modal applies nothing.
Future<void> showEventsFilterModal({
  required BuildContext context,
  required EventsFilter filter,
  required List<CategoryDefinition> categories,
  required ValueChanged<EventsFilter> onApplied,
}) {
  return showDesignSystemFilterModal(
    context: context,
    initialState: buildEventsFilterSheetState(
      context,
      filter: filter,
      categories: categories,
    ),
    onApplied: (sheetState) => onApplied(
      EventsFilter(
        categoryIds: sheetState.categoryField!.selectedIds,
        statusIds: sheetState.statusField!.selectedIds,
        withoutFinalReport: sheetState.toggles.single.value,
      ),
    ),
    fieldPageConfigs: {
      DesignSystemTaskFilterSection.category: DesignSystemFilterFieldPageConfig(
        searchHintText: context.messages.categorySearchPlaceholder,
      ),
    },
  );
}

/// Adapts [filter] into the filter-sheet model.
///
/// The categories mirror the Tasks filter — "Unassigned" first, then each
/// category with its own icon and colour — and the selection is intersected
/// with the options present, so a category deleted since it was picked drops
/// out instead of narrowing the list invisibly. The statuses are the event's
/// own, led by the one that stands for all that are still to be completed.
DesignSystemTaskFilterState buildEventsFilterSheetState(
  BuildContext context, {
  required EventsFilter filter,
  required Iterable<CategoryDefinition> categories,
}) {
  final messages = context.messages;
  final brightness = Theme.of(context).brightness;
  final options = [
    DesignSystemTaskFilterOption(
      id: '',
      label: messages.tasksQuickFilterUnassignedLabel,
    ),
    for (final category in categories)
      DesignSystemTaskFilterOption(
        id: category.id,
        label: category.name,
        icon: category.icon?.iconData,
        iconColor: colorFromCssHex(category.color),
      ),
  ];
  final optionIds = options.map((option) => option.id).toSet();

  return DesignSystemTaskFilterState(
    title: messages.eventsFilterTooltip,
    clearAllLabel: messages.clearButton,
    applyLabel: messages.tasksLabelsSheetApply,
    statusField: DesignSystemTaskFilterFieldState(
      label: messages.eventsStatusPickerTitle,
      options: [
        DesignSystemTaskFilterOption(
          id: EventsFilter.toCompleteId,
          label: messages.eventsFilterToComplete,
          icon: LottiIcons.radioUnselected,
        ),
        for (final status in EventStatus.values)
          DesignSystemTaskFilterOption(
            id: status.name,
            label: status.localizedLabel(context),
            icon: status.icon,
            iconColor: status.colorForBrightness(brightness),
          ),
      ],
      selectedIds: filter.statusIds,
      // A search finds cancelled events too.
      noneSelectedLabel: filter.query.trim().isEmpty
          ? messages.eventsFilterAllExceptCancelled
          : null,
    ),
    categoryField: DesignSystemTaskFilterFieldState(
      label: stripTrailingColon(messages.taskCategoryLabel),
      options: options,
      selectedIds: filter.categoryIds.intersection(optionIds),
    ),
    toggles: [
      DesignSystemTaskFilterToggle(
        id: 'without-final-report',
        label: messages.eventsFilterWithoutFinalReport,
        value: filter.withoutFinalReport,
        narrows: true,
      ),
    ],
  );
}
