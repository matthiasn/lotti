import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_goal_controller.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/widgets/modal/modal_utils.dart';
import 'package:lotti/widgets/picker/entity_picker_sheet.dart';
import 'package:material_ui/material_ui.dart';

/// The row of the steps, which are no goal and have no id.
const _steps = '';

/// Lets the user pick which of [goals], or the steps, lights the scene.
Future<void> showTunnelGoalPicker(
  BuildContext context,
  WidgetRef ref,
  List<GoalEntry> goals,
) => ModalUtils.showSinglePageModal<void>(
  context: context,
  title: context.messages.timeTunnelLightTitle,
  padding: EdgeInsets.zero,
  builder: (sheetContext) => EntityPickerSheet(
    mode: PickerMode.single,
    selectedId: ref.read(tunnelGoalProvider) ?? _steps,
    searchHintText: sheetContext.messages.goalPickerSearchHint,
    emptyMessage: sheetContext.messages.filterSelectionNoMatches,
    reserveFooterInset: false,
    entriesBuilder: (query) {
      final asked = query.toLowerCase();
      return [
        for (final (id, title, icon) in [
          (
            _steps,
            sheetContext.messages.goalChartStepsDaily,
            LottiIcons.walk,
          ),
          for (final goal in goals)
            (goal.meta.id, goal.data.title, LottiIcons.flag),
        ])
          if (title.toLowerCase().contains(asked))
            PickerItem(id: id, title: title, leading: Icon(icon)),
      ];
    },
    onPick: (id) {
      Navigator.of(sheetContext).pop();
      return ref
          .read(tunnelGoalProvider.notifier)
          .pick(id == _steps ? null : id);
    },
  ),
);
