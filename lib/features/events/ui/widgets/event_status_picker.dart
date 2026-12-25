import 'package:lotti/classes/event_status.dart';
import 'package:lotti/features/design_system/components/selection/design_system_selection_row.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/themes/event_status_colors.dart';
import 'package:lotti/widgets/modal/modal_utils.dart';
import 'package:material_ui/material_ui.dart';

/// The localized display label for an [EventStatus].
String eventStatusLabel(BuildContext context, EventStatus status) =>
    status.localizedLabel(context);

/// Opens the adaptive event-status picker and resolves to the chosen status,
/// or `null` when it is dismissed or the already-current status is tapped —
/// so re-picking the current status writes nothing.
///
/// It shares the task and project status pickers' chrome — a titled
/// single-page modal (bottom sheet on compact widths, dialog on wider ones)
/// with full-width [DesignSystemSelectionRow]s — so every status picker in the
/// app looks and behaves alike.
Future<EventStatus?> showEventStatusPicker({
  required BuildContext context,
  required EventStatus current,
  required bool isReportClosed,
}) {
  return ModalUtils.showSinglePageModal<EventStatus>(
    context: context,
    title: context.messages.eventsStatusPickerTitle,
    padding: EdgeInsets.zero,
    builder: (modalContext) => EventStatusModalContent(
      current: current,
      isReportClosed: isReportClosed,
    ),
  );
}

/// Modal body listing every [EventStatus] as an icon-led selection row, with a
/// trailing check on [current]. Tapping a row pops the route with that status,
/// or with `null` when it is [current], which leaves nothing to change.
class EventStatusModalContent extends StatelessWidget {
  const new({required this.current, required this.isReportClosed, super.key});

  final EventStatus current;

  /// Whether the event's report is closed. Until it is, the row for
  /// [EventStatus.completed] says that this is what completes the event.
  final bool isReportClosed;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final brightness = Theme.of(context).brightness;

    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final status in EventStatus.values)
            DesignSystemSelectionRow(
              key: ValueKey('event-status-${status.name}'),
              title: eventStatusLabel(context, status),
              subtitle: status == EventStatus.completed && !isReportClosed
                  ? context.messages.eventsStatusCompletedByReport
                  : null,
              type: DesignSystemSelectionRowType.singleSelect,
              selected: status == current,
              leading: Icon(
                status.icon,
                color: status.colorForBrightness(brightness),
                size: tokens.spacing.step6,
              ),
              onTap: () => Navigator.of(
                context,
              ).pop(status == current ? null : status),
            ),
        ],
      ),
    );
  }
}
