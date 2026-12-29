import 'package:lotti/features/daily_os_next/logic/day_log.dart';
import 'package:lotti/features/daily_os_next/ui/time_format.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_log_labels.dart';
import 'package:lotti/features/design_system/components/chips/design_system_chip.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// A chip for each kind the [entries] of a day are of, to show only the [chosen].
class DayLogFilters extends StatelessWidget {
  const new({
    required this.entries,
    required this.chosen,
    required this.isBeside,
    required this.onToggle,
    super.key,
  });

  final List<DayLogEntry> entries;
  final Set<DayLogKind> chosen;

  /// Beside the map, where there is less room.
  final bool isBeside;
  final ValueChanged<DayLogKind> onToggle;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final chips = [
      for (final kind in DayLogKind.values)
        if (entries.where((it) => it.kind == kind) case final ofKind
            when ofKind.isNotEmpty)
          if (switch (kind) {
                .recording => (messages.queryRecordings, null),
                .time => (
                  messages.dailyOsBriefingTimeLabel,
                  formatMinutesCompact(
                    ofKind
                        .fold(Duration.zero, (sum, it) => sum + it.tracked)
                        .inMinutes,
                  ),
                ),
                .photo => (messages.eventsPhotosSection, null),
                .video => (
                  messages.journalLinkedEntriesActivityFilterVideos,
                  null,
                ),
                .note => (messages.queryNotes, null),
                .listening => (
                  messages.entryTypeLabelListen,
                  '${ofKind.fold(0, (sum, it) => sum + it.listens.length)}',
                ),
              }
              case (final name, final length))
            Tooltip(
              message: isBeside ? name : '',
              child: DesignSystemChip(
                label: [
                  // Its icon says so where there is less room.
                  if (!isBeside) name,
                  length ?? '${ofKind.length}',
                ].join(' '),
                leadingIcon: dayLogIcon(kind),
                selected: chosen.contains(kind),
                onPressed: () => onToggle(kind),
              ),
            ),
    ];
    return Padding(
      // Beside the map level with it.
      padding: EdgeInsets.only(top: isBeside ? 0 : tokens.spacing.sectionGap),
      // In one line, for what is below it to begin on the first screen.
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: tokens.spacing.step5),
        child: Row(spacing: tokens.spacing.step3, children: chips),
      ),
    );
  }
}
