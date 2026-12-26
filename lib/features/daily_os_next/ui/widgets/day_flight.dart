import 'dart:math' as math;

import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/daily_os_next/logic/day_log.dart';
import 'package:lotti/features/daily_os_next/state/actual_time_blocks_provider.dart';
import 'package:lotti/features/daily_os_next/ui/category_color.dart';
import 'package:lotti/features/daily_os_next/ui/time_format.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_log_labels.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_timeline_fold_surface.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_icon_action.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/design_system/components/toasts/toast_messenger.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/logic/repositories/journal_repository.dart';
import 'package:lotti/services/nav_service.dart' show beamToNamed;
import 'package:lotti/widgets/modal/confirmation_modal.dart';
import 'package:material_ui/material_ui.dart';

/// Goes through the [entries] of a day in the order they happened: one at a time, or
/// from anywhere on its hours to anywhere else.
class DayFlightControls extends StatelessWidget {
  const new({
    required this.entries,
    required this.current,
    required this.onPick,
    super.key,
  });

  final List<DayLogEntry> entries;

  /// The id of the one it is at.
  final String? current;
  final ValueChanged<DayLogEntry> onPick;

  @override
  Widget build(BuildContext context) {
    final messages = context.messages;
    final at = entries.indexWhere((it) => it.id == current);
    VoidCallback? to(int index) =>
        at < 0 || entries.elementAtOrNull(index) == null
        ? null
        : () => onPick(entries[index]);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DesignSystemIconAction(
          icon: LottiIcons.chevronLeft,
          tooltip: messages.dailyOsNextMapEarlier,
          onPressed: at == 0 ? null : to(at - 1),
        ),
        Expanded(
          child: DayHourStrip(
            entries: entries,
            current: current,
            onPick: onPick,
          ),
        ),
        DesignSystemIconAction(
          icon: LottiIcons.chevronRight,
          tooltip: messages.dailyOsNextMapLater,
          onPressed: to(at + 1),
        ),
      ],
    );
  }
}

/// The hours a strip for these [entries] has: a working day, so that most days look
/// alike, and more where something was recorded before or after it.
({int from, int to}) dayStripHours(List<DayLogEntry> entries) => (
  from: entries.fold(8, (hour, it) => math.min(hour, it.at.hour)),
  to: entries.fold(
    20,
    (hour, it) => math.max(hour, (_endOf(it) / 60).ceil()),
  ),
);

/// In minutes of the day. What ran past midnight ends with it here.
int _startOf(DayLogEntry entry) => entry.at.hour * 60 + entry.at.minute;
int _endOf(DayLogEntry entry) =>
    math.min(24 * 60, _startOf(entry) + entry.tracked.inMinutes);

/// When the [entries] of a day were made: a dot for each on the hours of the day, and
/// a bar for as long as time was tracked. A dot is hollow where no place was saved.
///
/// A tap or a drag picks the entry nearest to it.
class DayHourStrip extends StatelessWidget {
  const new({
    required this.entries,
    required this.current,
    required this.onPick,
    super.key,
  });

  final List<DayLogEntry> entries;
  final String? current;
  final ValueChanged<DayLogEntry> onPick;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final now = entries.firstWhereOrNull((it) => it.id == current);
    final hours = dayStripHours(entries);
    final style = tokens.typography.styles.others.caption.copyWith(
      color: tokens.colors.text.mediumEmphasis,
    );
    final scaler = MediaQuery.textScalerOf(context);
    return Semantics(
      container: true,
      label: context.messages.dailyOsNextMapHours,
      value: now == null
          ? null
          : '${formatClock(context, now.at)}, ${dayLogTitle(context, now)}',
      child: SizedBox(
        height:
            TapTargets.minimum -
            tokens.spacing.step3 +
            scaler.scale(tokens.typography.lineHeight.caption),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            // The ring around the first and the last.
            final edge = tokens.spacing.step3 + BorderWidths.emphasis;
            double place(int minutes) =>
                edge +
                (minutes - hours.from * 60) /
                    ((hours.to - hours.from) * 60) *
                    (width - 2 * edge);
            void pickAt(Offset spot) {
              final nearest = minBy(
                entries,
                (it) => (place(_startOf(it)) - spot.dx).abs(),
              );
              if (nearest != null && nearest.id != current) onPick(nearest);
            }

            return MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapUp: (details) => pickAt(details.localPosition),
                onHorizontalDragUpdate: (details) =>
                    pickAt(details.localPosition),
                child: TweenAnimationBuilder(
                  tween: Tween<double>(
                    end: place(now == null ? hours.from * 60 : _startOf(now)),
                  ),
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : MotionDurations.medium2,
                  curve: MotionCurves.standard,
                  builder: (context, ring, _) => CustomPaint(
                    size: Size.infinite,
                    painter: _StripPainter(
                      tokens: tokens,
                      style: style,
                      scaler: scaler,
                      ring: now == null ? null : ring,
                      marks: [
                        for (final entry in entries)
                          (
                            from: place(_startOf(entry)),
                            to: place(_endOf(entry)),
                            color: _colorOf(context, entry),
                            isPlaced: entry.place != null,
                          ),
                      ],
                      hours: [
                        for (var hour = hours.from; hour <= hours.to; hour++)
                          (
                            at: place(hour * 60),
                            label: formatTimelineHourLabel(context, hour),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

Color _colorOf(BuildContext context, DayLogEntry entry) =>
    switch (entry.categoryId) {
      final id? => categoryColorFromHex(cachedCategoryById(id)?.color ?? ''),
      null => context.designTokens.colors.text.mediumEmphasis,
    };

typedef _Mark = ({double from, double to, Color color, bool isPlaced});

class _StripPainter extends CustomPainter {
  const new({
    required this.tokens,
    required this.style,
    required this.scaler,
    required this.ring,
    required this.marks,
    required this.hours,
  });

  final DsTokens tokens;
  final TextStyle style;
  final TextScaler scaler;

  /// Around the one it is at.
  final double? ring;
  final List<_Mark> marks;
  final List<({double at, String label})> hours;

  @override
  void paint(Canvas canvas, Size size) {
    final spacing = tokens.spacing;
    // Level with the buttons beside it.
    const y = TapTargets.minimum / 2;
    final dot = spacing.step2;
    canvas.drawLine(
      Offset(hours.first.at, y),
      Offset(hours.last.at, y),
      Paint()
        ..color = tokens.colors.decorative.level02
        ..strokeWidth = BorderWidths.hairline,
    );
    for (final (:from, :to, :color, isPlaced: _) in marks) {
      if (to == from) continue;
      canvas.drawRRect(
        RRect.fromLTRBR(from, y - dot, to, y + dot, Radius.circular(dot)),
        Paint()..color = color.withValues(alpha: 0.4),
      );
    }
    for (final (:from, to: _, :color, :isPlaced) in marks) {
      final at = Offset(from, y);
      canvas
        // Off its neighbours, and nothing shows through a hollow one.
        ..drawCircle(
          at,
          dot + BorderWidths.hairline,
          Paint()..color = tokens.colors.background.level01,
        )
        ..drawCircle(
          at,
          isPlaced ? dot : dot - BorderWidths.emphasis / 2,
          Paint()
            ..color = color
            ..style = isPlaced ? PaintingStyle.fill : PaintingStyle.stroke
            ..strokeWidth = BorderWidths.emphasis,
        );
    }
    if (ring case final ring?) {
      canvas.drawCircle(
        Offset(ring, y),
        spacing.step3,
        Paint()
          ..color = tokens.colors.text.highEmphasis
          ..style = PaintingStyle.stroke
          ..strokeWidth = BorderWidths.emphasis,
      );
    }
    _paintHours(canvas, size);
  }

  /// As many of the hours as there is room for, evenly.
  void _paintHours(Canvas canvas, Size size) {
    final words = [
      for (final (at: _, :label) in hours)
        TextPainter(
          text: TextSpan(text: label, style: style),
          textDirection: TextDirection.ltr,
          textScaler: scaler,
        )..layout(),
    ];
    final widest = words.fold<double>(
      0,
      (most, it) => math.max(most, it.width),
    );
    final apart = hours[1].at - hours[0].at;
    final step = [2, 3, 4, 6].firstWhere(
      (it) => apart * it > widest + tokens.spacing.step3,
      orElse: () => 12,
    );
    for (var i = 0; i < hours.length; i += step) {
      words[i].paint(
        canvas,
        Offset(
          (hours[i].at - words[i].width / 2).clamp(
            0,
            math.max(0, size.width - words[i].width),
          ),
          size.height - words[i].height,
        ),
      );
    }
    for (final it in words) {
      it.dispose();
    }
  }

  @override
  bool shouldRepaint(_StripPainter oldDelegate) => true;
}

/// The entry a day's map is at, with what can be done with it there: open it, and take
/// a wrong location off it.
class DayFlightEntry extends ConsumerWidget {
  const new({required this.entry, this.isInRow = false, super.key});

  final DayLogEntry entry;

  /// One line high, over the map.
  final bool isInRow;

  Future<void> _removePlace(BuildContext context, WidgetRef ref) async {
    final messages = context.messages;
    final repository = ref.read(journalRepositoryProvider);
    final isSure = await showConfirmationModal(
      context: context,
      title: messages.dailyOsNextMapRemovePlaceTitle,
      message: messages.dailyOsNextMapRemovePlaceMessage,
      confirmLabel: messages.dailyOsNextMapRemovePlace,
    );
    if (!isSure || await repository.removeGeolocation(entry.id)) return;
    if (context.mounted) {
      context.showToast(
        tone: DesignSystemToastTone.error,
        title: messages.dailyOsNextMapRemovePlaceFailed,
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final styles = tokens.typography.styles;
    final title = Text(
      dayLogTitle(context, entry),
      maxLines: isInRow ? 1 : 2,
      overflow: TextOverflow.ellipsis,
      style: styles.subtitle.subtitle2.copyWith(
        color: tokens.colors.text.highEmphasis,
      ),
    );
    final time = Text(
      formatClock(context, entry.at),
      style: styles.others.caption.copyWith(
        color: tokens.colors.text.mediumEmphasis,
      ),
    );
    final actions = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        DesignSystemIconAction(
          icon: LottiIcons.openPage,
          tooltip: messages.dailyOsNextMapOpenEntry,
          onPressed: () => beamToNamed('/journal/${entry.id}'),
        ),
        if (entry.place != null)
          DesignSystemIconAction(
            icon: LottiIcons.locationOff,
            tooltip: messages.dailyOsNextMapRemovePlace,
            onPressed: () => _removePlace(context, ref),
          ),
      ],
    );
    return isInRow
        ? Row(
            spacing: tokens.spacing.step3,
            children: [
              time,
              Expanded(child: title),
              actions,
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              time,
              title,
              // The first glyph under the words, not its larger target.
              Transform.translate(
                offset: const Offset(
                  -(TapTargets.minimum - IconSizes.s) / 2,
                  0,
                ),
                child: actions,
              ),
            ],
          );
  }
}
