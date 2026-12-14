import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/features/daily_os_next/state/day_focus_provider.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_block_task_picker.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_row_scaffold.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_section_header.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/live_task_metadata.dart';
import 'package:lotti/features/design_system/components/cards/ds_rows_card.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/services/nav_service.dart' show beamToNamed;
import 'package:material_ui/material_ui.dart';

/// The day's one thing at the head of the agenda: the task that must happen
/// on [date]. Set, it shows the task with its category dot, a check once it
/// is done, opens the task on a tap and clears with its close button. Unset,
/// today and the days ahead offer to pick it; a day gone by without one
/// shows nothing. A hidden one thing (private, or outside a lockdown) shows
/// nothing either, and offers no pick that would replace it.
///
/// Renders nothing while it first loads, and keeps the shown row through a
/// reload.
class DayFocusCard extends ConsumerWidget {
  const new({required this.date, super.key});

  /// The local day whose one thing is shown.
  final DateTime date;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final focus = ref.watch(dayFocusProvider(date));
    if (!focus.hasValue) return const SizedBox.shrink();
    final value = focus.value;
    if (value != null && !watchDayFocusVisible(ref.watch, value)) {
      return const SizedBox.shrink();
    }
    final now = clock.now();
    final past = date.isBefore(DateTime(now.year, now.month, now.day));
    if (value == null && past) return const SizedBox.shrink();
    return Column(
      key: const ValueKey('daily_os_agenda_focus'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DaySectionHeader(label: context.messages.dailyOsNextAgendaFocus),
        DsRowsCard(
          rows: [
            if (value == null)
              _PickFocusRow(date: date)
            else
              _FocusRow(date: date, focus: value),
          ],
        ),
        // It heads the list, so its gap is after it.
        SizedBox(height: context.designTokens.spacing.sectionGap),
      ],
    );
  }
}

class _FocusRow extends ConsumerWidget {
  const new({required this.date, required this.focus});

  final DateTime date;
  final DayFocus focus;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final task = focus.task;
    final taskId = focus.item.taskId;
    final live = watchLiveTaskMetadata(ref, taskId);
    final done = task?.data.status is TaskDone;
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: taskId == null ? null : () => beamToNamed('/tasks/$taskId'),
        child: DayRowScaffold(
          time: '',
          leading: done
              ? Icon(
                  LottiIcons.confirm,
                  key: const ValueKey('daily_os_agenda_focus_done'),
                  size: tokens.typography.size.caption,
                  color: tokens.colors.alert.success.ink,
                )
              : DayCategoryDot(
                  colorHex: live.categoryColorHex ?? '',
                  name: live.categoryName,
                ),
          // The close glyph in the chevron's slot, so the row keeps the
          // height and the trailing line of the rows under it.
          trailing: Tooltip(
            message: messages.dailyOsNextAgendaFocusClear,
            child: Semantics(
              button: true,
              label: messages.dailyOsNextAgendaFocusClear,
              excludeSemantics: true,
              child: InkResponse(
                key: const ValueKey('daily_os_agenda_focus_clear'),
                onTap: () => setDayFocusFor(ref, date, null),
                child: const DayRowTrailing(icon: LottiIcons.close),
              ),
            ),
          ),
          below: done
              ? Text(
                  messages.dailyOsNextAgendaFocusDone,
                  style: tokens.typography.styles.others.caption.copyWith(
                    color: tokens.colors.alert.success.ink,
                  ),
                )
              : null,
          child: Text(
            live.title ?? task?.data.title ?? focus.item.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: tokens.typography.styles.body.bodySmall.copyWith(
              fontWeight: tokens.typography.weight.semiBold,
              color: tokens.colors.text.highEmphasis,
            ),
          ),
        ),
      ),
    );
  }
}

class _PickFocusRow extends ConsumerWidget {
  const new({required this.date});

  final DateTime date;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        key: const ValueKey('daily_os_agenda_focus_pick'),
        onTap: () async {
          // Read before the picker opens: a one thing synced in meanwhile
          // replaces this row, and the pick must still be saved.
          final save = saveDayFocusWith(ref);
          final task = await ref.read(dayBlockTaskPickerProvider)(context);
          if (task != null) await save(date, task);
        },
        child: DayRowScaffold(
          time: '',
          leading: Icon(
            LottiIcons.add,
            size: tokens.typography.size.caption,
            color: tokens.colors.text.mediumEmphasis,
          ),
          child: Text(
            context.messages.dailyOsNextAgendaFocusPick,
            style: tokens.typography.styles.body.bodySmall.copyWith(
              color: tokens.colors.text.mediumEmphasis,
            ),
          ),
        ),
      ),
    );
  }
}
