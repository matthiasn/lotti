import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lotti/features/daily_os_next/state/day_log_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_map_shown_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_task_notes_provider.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_map.dart';
import 'package:lotti/features/design_system/theme/breakpoints.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/insights/ui/widgets/insights_format.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_moments.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_scene.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';
import 'package:lotti/features/time_tunnel/repository/time_tunnel_repository.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_motion_controller.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_year_controller.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/widgets/modal/modal_utils.dart';
import 'package:material_ui/material_ui.dart';

/// How much of the day in focus shows above the year strip.
enum TunnelDayDetail {
  /// The two categories with the most time, by name.
  line,

  /// Where all of its time went, in a fifth of the screen at most.
  summary,

  /// Everything: the tasks, the events and the people of the day.
  full,
}

/// The day in focus, above the year strip and in its colours. It follows the
/// traveller whatever its size, and grows from one line to all the day held.
class TunnelDayPanel extends StatelessWidget {
  const new({
    required this.scene,
    required this.motion,
    required this.detail,
    required this.onDetail,
    required this.fullHeight,
    required this.onOpenMoment,
    required this.goTo,
    this.lineIn = _alone,
    super.key,
  });

  final TunnelScene scene;
  final TunnelMotionController motion;
  final TunnelDayDetail detail;
  final ValueChanged<TunnelDayDetail> onDetail;

  /// The room there is for [TunnelDayDetail.full].
  final double fullHeight;
  final ValueChanged<TunnelPlacedMoment> onOpenMoment;

  /// Leaves for the page at a path; null when there is no way there.
  final VoidCallback? Function(String path) goTo;

  /// The row [TunnelDayDetail.line] is a part of. It has no line in a year
  /// without any tracked time.
  final Widget Function(Widget? line) lineIn;

  static Widget _alone(Widget? line) => line ?? const SizedBox.shrink();

  /// The most of the screen the summary takes.
  static const double _summaryShare = 0.2;

  @override
  Widget build(BuildContext context) {
    // A year without any tracked time has nothing to add to its events.
    if (scene.year.daySeconds.isEmpty) return lineIn(null);
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final panel = ListenableBuilder(
      listenable: motion,
      builder: (context, _) {
        final day = scene.year.dayAt(motion.tau);
        final times = scene.timeOn(day);
        if (detail == TunnelDayDetail.line) {
          return lineIn(
            _DayLine(
              times: times,
              onTap: () => onDetail(TunnelDayDetail.summary),
            ),
          );
        }
        final full = detail == TunnelDayDetail.full;
        return ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: kActionListContentMaxWidth,
            maxHeight: full
                ? fullHeight
                : MediaQuery.sizeOf(context).height * _summaryShare,
          ),
          child: _DayBoard(
            times: times,
            detail: detail,
            onDetail: onDetail,
            rows: full
                ? _DayRows(
                    day: day,
                    times: times,
                    scene: scene,
                    onOpenMoment: onOpenMoment,
                    goTo: goTo,
                  )
                : null,
          ),
        );
      },
    );
    // An animation of no length fails during layout.
    if (reduceMotion) return panel;
    return AnimatedSize(
      duration: MotionDurations.medium2,
      curve: MotionCurves.emphasizedDecelerate,
      alignment: Alignment.bottomCenter,
      child: panel,
    );
  }
}

String _nameOf(BuildContext context, TunnelTime time) =>
    time.category?.name ?? context.messages.insightsUncategorized;

/// The legend of the strip for this day: its two largest categories, and the
/// way to the rest.
class _DayLine extends StatelessWidget {
  const new({required this.times, required this.onTap});

  final List<TunnelTime> times;
  final VoidCallback onTap;

  /// How many names there is room for beside the other controls. One that can
  /// be read says more than two that cannot.
  static int _most(BuildContext context, double width) =>
      width < MediaQuery.textScalerOf(context).scale(_twoNames) ? 1 : 2;
  static const double _twoNames = 160;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final style = tokens.typography.styles.others.caption.copyWith(
      color: tokens.colors.text.highEmphasis,
    );
    return Semantics(
      button: true,
      hint: context.messages.timeTunnelShowDay,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          key: const ValueKey('timeTunnelShowDay'),
          onTap: onTap,
          borderRadius: BorderRadius.circular(tokens.radii.badgesPills),
          child: Padding(
            padding: EdgeInsets.symmetric(
              vertical: tokens.spacing.step4,
              horizontal: tokens.spacing.step3,
            ),
            child: LayoutBuilder(
              builder: (context, constraints) => Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (times.isEmpty)
                    Flexible(
                      child: Text(
                        context.messages.timeTunnelNothingTracked,
                        style: style.copyWith(
                          color: tokens.colors.text.mediumEmphasis,
                        ),
                      ),
                    ),
                  for (final time in times.take(
                    _most(context, constraints.maxWidth),
                  )) ...[
                    _Dot(category: time.category),
                    SizedBox(width: tokens.spacing.step2),
                    Flexible(
                      child: Text(
                        _nameOf(context, time),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: style,
                      ),
                    ),
                    SizedBox(width: tokens.spacing.step4),
                  ],
                  if (times.isEmpty) SizedBox(width: tokens.spacing.step4),
                  Icon(
                    LottiIcons.more,
                    size: tokens.typography.lineHeight.caption,
                    color: tokens.colors.text.highEmphasis,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The card both larger sizes share: the total, one bar of the whole day, and
/// below it the categories, or [rows] in their place.
class _DayBoard extends StatelessWidget {
  const new({
    required this.times,
    required this.detail,
    required this.onDetail,
    required this.rows,
  });

  final List<TunnelTime> times;
  final TunnelDayDetail detail;
  final ValueChanged<TunnelDayDetail> onDetail;
  final Widget? rows;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final local = MaterialLocalizations.of(context);
    final full = detail == TunnelDayDetail.full;
    final total = times.fold(0, (sum, time) => sum + time.seconds);
    final smaller = full ? TunnelDayDetail.summary : TunnelDayDetail.line;
    return Material(
      color: tokens.colors.background.level01,
      borderRadius: BorderRadius.circular(tokens.radii.m),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Pulled up it grows, pulled down it shrinks.
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onVerticalDragEnd: (details) {
              final speed = details.primaryVelocity ?? 0;
              if (speed > 0) onDetail(smaller);
              if (speed < 0) onDetail(TunnelDayDetail.full);
            },
            child: Padding(
              padding: EdgeInsetsDirectional.only(start: tokens.spacing.step5),
              child: Row(
                children: [
                  Expanded(
                    child: _DayTotal(seconds: total),
                  ),
                  if (!full)
                    IconButton(
                      key: const ValueKey('timeTunnelDayMore'),
                      icon: const Icon(LottiIcons.chevronUp),
                      color: tokens.colors.text.mediumEmphasis,
                      tooltip: local.collapsedIconTapHint,
                      onPressed: () => onDetail(TunnelDayDetail.full),
                    ),
                  IconButton(
                    key: const ValueKey('timeTunnelDayLess'),
                    icon: Icon(
                      full ? LottiIcons.chevronDown : LottiIcons.close,
                    ),
                    color: tokens.colors.text.mediumEmphasis,
                    tooltip: full
                        ? local.expandedIconTapHint
                        : local.closeButtonTooltip,
                    onPressed: () => onDetail(smaller),
                  ),
                ],
              ),
            ),
          ),
          if (total > 0)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: tokens.spacing.step5),
              child: TunnelTimeBar(times: times),
            ),
          Flexible(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                tokens.spacing.step5,
                tokens.spacing.step3,
                tokens.spacing.step5,
                tokens.spacing.step4,
              ),
              child: rows ?? TunnelTimeLegend(times: times),
            ),
          ),
        ],
      ),
    );
  }
}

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
