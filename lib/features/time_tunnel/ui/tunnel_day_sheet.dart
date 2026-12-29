import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lotti/features/daily_os_next/logic/day_log.dart';
import 'package:lotti/features/daily_os_next/state/day_log_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_map_shown_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_task_notes_provider.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_listens.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_log_labels.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_map.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/insights/ui/widgets/insights_format.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_moments.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_scene.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';
import 'package:lotti/features/time_tunnel/repository/time_tunnel_repository.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_year_controller.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/widgets/modal/modal_utils.dart';
import 'package:material_ui/material_ui.dart';

String _nameOf(BuildContext context, TunnelTime time) =>
    time.category?.name ?? context.messages.insightsUncategorized;

class _DayTotal extends StatelessWidget {
  const new({required this.seconds});

  final int seconds;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    return Text(
      seconds == 0
          ? context.messages.timeTunnelNothingTracked
          : context.messages.timeTunnelTracked(formatDurationCompact(seconds)),
      style: tokens.typography.styles.subtitle.subtitle2.copyWith(
        color: tokens.colors.text.highEmphasis,
      ),
    );
  }
}

/// All that [day] held, in a sheet of its own.
Future<void> showTunnelDay(
  BuildContext context, {
  required TunnelScene scene,
  required DateTime day,
  required ValueChanged<TunnelPlacedMoment> onOpenMoment,
  required VoidCallback? Function(String path) goTo,
}) => ModalUtils.showSinglePageModal<void>(
  context: context,
  title: DateFormat.yMMMMd(
    Localizations.localeOf(context).toString(),
  ).format(day),
  builder: (sheetContext) {
    void close() => Navigator.of(sheetContext).pop();
    final times = scene.timeOn(day);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: sheetContext.designTokens.spacing.step3,
      children: [
        _DayTotal(seconds: times.fold(0, (sum, it) => sum + it.seconds)),
        if (times.isNotEmpty) TunnelTimeBar(times: times),
        _DayPlaces(day: day),
        _DayMusic(
          day: day,
          onOpen: (path) => switch (goTo(path)) {
            null => null,
            final go => () {
              close();
              go();
            }(),
          },
        ),
        _DayRows(
          day: day,
          times: times,
          scene: scene,
          onOpenMoment: (placed) {
            close();
            onOpenMoment(placed);
          },
          goTo: (path) => switch (goTo(path)) {
            null => null,
            final go => () {
              close();
              go();
            },
          },
        ),
      ],
    );
  },
);

/// Where the day was, for as long as anything recorded on it has a place.
class _DayPlaces extends ConsumerWidget {
  const new({required this.day});

  final DateTime day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entries = ref.watch(dayLogProvider(day)).value ?? const [];
    final isShown = ref.watch(dayMapShownProvider).value;
    if (isShown == null || entries.every((it) => it.place == null)) {
      return const SizedBox.shrink();
    }
    if (!isShown) {
      return const Align(
        alignment: AlignmentDirectional.centerStart,
        child: ShowDayMapButton(),
      );
    }
    return SizedBox(
      height: 1.5 * context.designTokens.spacing.step13,
      child: DayMap(entries: entries),
    );
  }
}

/// What the user listened to that day, all of it in one.
class _DayMusic extends ConsumerWidget {
  const new({required this.day, required this.onOpen});

  final DateTime day;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    final listens = [
      for (final it
          in ref.watch(dayLogProvider(day)).value ?? const <DayLogEntry>[])
        ...it.listens,
    ];
    if (listens.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _DayRow(
          icon: LottiIcons.music,
          title: listenCounts(context.messages, listens),
          onTap: null,
        ),
        Padding(
          padding: EdgeInsets.only(
            left: tokens.spacing.step5 + tokens.spacing.step3,
          ),
          child: DayListens(
            DayLogEntry.listening(listens),
            onOpen: (listen) => onOpen('/journal/${listen.meta.id}'),
          ),
        ),
      ],
    );
  }
}

/// The [times] of a day or a month as one bar, each category as wide as its share.
class TunnelTimeBar extends StatelessWidget {
  const new({required this.times, super.key});

  final List<TunnelTime> times;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(tokens.radii.badgesPills),
        child: SizedBox(
          height: tokens.spacing.step3,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: tokens.spacing.step1,
            children: [
              for (final time in times)
                Expanded(
                  flex: time.seconds,
                  child: ColoredBox(color: _colorOf(context, time.category)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

Color _colorOf(BuildContext context, TunnelCurrent? category) =>
    category?.color ?? context.designTokens.colors.text.lowEmphasis;

/// Every category of the [times] with its time, side by side.
class TunnelTimeLegend extends StatelessWidget {
  const new({required this.times, super.key});

  final List<TunnelTime> times;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final gap = tokens.spacing.step5;
    return LayoutBuilder(
      builder: (context, constraints) {
        // Narrower than this a name and its time no longer fit.
        final least = MediaQuery.textScalerOf(
          context,
        ).scale(tokens.spacing.step10 + tokens.spacing.step11);
        final columns = math.max(
          1,
          (constraints.maxWidth + gap) ~/ (least + gap),
        );
        return Wrap(
          spacing: gap,
          runSpacing: tokens.spacing.step2,
          children: [
            for (final time in times)
              SizedBox(
                // Rounded down, so the last of a row never wraps.
                width: ((constraints.maxWidth - gap * (columns - 1)) / columns)
                    .floorToDouble(),
                child: _DayCategory(time: time),
              ),
          ],
        );
      },
    );
  }
}

class _DayCategory extends StatelessWidget {
  const new({required this.time, this.strong = false});

  final TunnelTime time;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final styles = tokens.typography.styles;
    final style = (strong ? styles.subtitle.subtitle2 : styles.others.caption)
        .copyWith(color: tokens.colors.text.highEmphasis);
    return MergeSemantics(
      child: Row(
        children: [
          _Dot(category: time.category),
          SizedBox(width: tokens.spacing.step3),
          Expanded(
            child: Text(
              _nameOf(context, time),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: style,
            ),
          ),
          SizedBox(width: tokens.spacing.step3),
          Text(
            formatDurationCompact(time.seconds),
            style: style.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const new({required this.category});

  final TunnelCurrent? category;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: _colorOf(context, category),
      shape: BoxShape.circle,
    ),
    child: SizedBox.square(dimension: context.designTokens.spacing.step3),
  );
}

/// All the day held: its events and people, then each category with what its
/// time was tracked on. Every row leads to the original.
class _DayRows extends ConsumerWidget {
  const new({
    required this.day,
    required this.times,
    required this.scene,
    required this.onOpenMoment,
    required this.goTo,
  });

  final DateTime day;
  final List<TunnelTime> times;
  final TunnelScene scene;
  final ValueChanged<TunnelPlacedMoment> onOpenMoment;
  final VoidCallback? Function(String path) goTo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    final entries = ref.watch(tunnelDayEntriesProvider(day)).value ?? const [];
    final notes = ref.watch(dayTaskNotesProvider(day)).value ?? const {};
    bool isToday(DateTime at) => DateUtils.isSameDay(at, day);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final placed in scene.moments)
          // A quiet memory does not come up by itself, here neither.
          if (isToday(placed.moment.at) &&
              !placed.moment.isHushed &&
              !placed.moment.isPerson)
            _DayRow(
              icon: switch (placed.moment.checkIn) {
                null when placed.moment.isSummary => LottiIcons.folder,
                null => LottiIcons.eventConfirmed,
                final checkIn when checkIn.isPost => LottiIcons.chat,
                final checkIn when checkIn.recording != null =>
                  LottiIcons.voice,
                _ => LottiIcons.note,
              },
              title: placed.moment.title,
              onTap: () => onOpenMoment(placed),
            ),
        for (final person in scene.year.currents)
          if (person.kind == TunnelCurrentKind.person &&
              person.contacts.any(isToday))
            _DayRow(
              icon: LottiIcons.person,
              title: person.name,
              onTap: goTo('/people/${person.id}'),
            ),
        for (final time in times) ...[
          SizedBox(height: tokens.spacing.step4),
          _DayCategory(time: time, strong: true),
          for (final entry in entries)
            if (_isOf(entry, time))
              _DayRow(
                title: entry.title,
                note: notes[entry.id],
                seconds: entry.seconds,
                onTap: goTo(
                  '/${entry.isTask ? 'tasks' : 'journal'}/${entry.id}',
                ),
              ),
        ],
      ],
    );
  }

  bool _isOf(TunnelDayEntry entry, TunnelTime time) =>
      scene.categoryOf(entry.categoryId) == time.category;
}

class _DayRow extends StatelessWidget {
  const new({
    required this.title,
    required this.onTap,
    this.icon,
    this.seconds,
    this.note,
  });

  final String title;
  final VoidCallback? onTap;
  final IconData? icon;
  final int? seconds;

  /// What was done on it that day.
  final String? note;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final style = tokens.typography.styles.body.bodySmall.copyWith(
      color: tokens.colors.text.mediumEmphasis,
    );
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(tokens.radii.s),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: tokens.spacing.step3),
        child: Row(
          crossAxisAlignment: note == null
              ? CrossAxisAlignment.center
              : CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: tokens.spacing.step5,
              child: icon == null
                  ? null
                  : Icon(
                      icon,
                      size: tokens.spacing.step5,
                      color: tokens.colors.text.mediumEmphasis,
                    ),
            ),
            SizedBox(width: tokens.spacing.step3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: style.copyWith(
                      color: tokens.colors.text.highEmphasis,
                    ),
                  ),
                  if (note case final note?)
                    Padding(
                      padding: EdgeInsets.only(top: tokens.spacing.step1),
                      child: Text(note, style: style),
                    ),
                ],
              ),
            ),
            if (seconds case final seconds?) ...[
              SizedBox(width: tokens.spacing.step3),
              Text(
                formatDurationCompact(seconds),
                style: style.copyWith(
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
