import 'dart:math' as math;

import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/daily_os_next/logic/day_log.dart';
import 'package:lotti/features/daily_os_next/state/actual_time_blocks_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_log_provider.dart';
import 'package:lotti/features/daily_os_next/ui/category_color.dart';
import 'package:lotti/features/daily_os_next/ui/time_format.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_listens.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_log_labels.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_map_camera.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_row_scaffold.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_timeline_fold_surface.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_icon_action.dart';
import 'package:lotti/features/design_system/components/context_menus/design_system_context_menu.dart';
import 'package:lotti/features/design_system/components/context_menus/design_system_context_menu_button.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/design_system/components/toasts/toast_messenger.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/journal/ui/widgets/journal_image_resolver.dart';
import 'package:lotti/features/speech/ui/widgets/audio_player.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/logic/repositories/journal_repository.dart';
import 'package:lotti/services/nav_service.dart' show beamToNamed;
import 'package:lotti/utils/date_utils_extension.dart';
import 'package:lotti/widgets/media/thumb_hash_backed_image.dart';
import 'package:lotti/widgets/misc/map_gestures.dart';
import 'package:lotti/widgets/modal/confirmation_modal.dart';
import 'package:material_ui/material_ui.dart';

/// Goes through the [entries] of a day in the order they happened: one at a time, or
/// from anywhere on its hours to anywhere else.
class DayFlightControls extends StatelessWidget {
  const new({
    required this.entries,
    required this.current,
    required this.onPick,
    this.last,
    this.pointed,
    super.key,
  });

  final List<DayLogEntry> entries;

  /// The one under the pointer on the map, which the hours name as one under it here.
  final DayLogEntry? pointed;

  /// The id of the one it is at. From none it goes on from the [last], and sets off to
  /// the first where there was none.
  final String? current;
  final String? last;
  final ValueChanged<DayLogEntry> onPick;

  @override
  Widget build(BuildContext context) {
    final messages = context.messages;
    final at = entries.indexWhere((it) => it.id == (current ?? last));
    VoidCallback? to(int index) => index < 0 || index >= entries.length
        ? null
        : () => onPick(entries[index]);
    final earlier = to(at - 1);
    final later = to(at + 1);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MapPlateButton(
          icon: LottiIcons.chevronLeft,
          label: messages.dailyOsNextMapEarlier,
          hasLabel: false,
          onPressed: earlier,
        ),
        Expanded(
          child: DayHourStrip(
            entries: entries,
            current: current,
            last: last,
            pointed: pointed,
            onPick: onPick,
            onEarlier: earlier,
            onLater: later,
          ),
        ),
        MapPlateButton(
          icon: LottiIcons.chevronRight,
          label: messages.dailyOsNextMapLater,
          hasLabel: false,
          onPressed: later,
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

/// Moves those of the [places] apart that are closer than [apart], as little as can be,
/// between [from] and [to]. They are in order and stay so.
List<double> spreadApart(
  List<double> places,
  double apart,
  double from,
  double to,
) {
  final step = math.min(
    apart,
    (to - from) / math.max(1, places.length - 1),
  );
  // Those that touch share the middle of where they should be.
  final runs = <({double sum, int count})>[];
  for (final (i, place) in places.indexed) {
    var run = (sum: place - i * step, count: 1);
    while (runs.isNotEmpty &&
        runs.last.sum / runs.last.count > run.sum / run.count) {
      final before = runs.removeLast();
      run = (sum: before.sum + run.sum, count: before.count + run.count);
    }
    runs.add(run);
  }
  final starts = [
    for (final run in runs)
      for (var i = 0; i < run.count; i++) run.sum / run.count,
  ];
  final latest = to - (places.length - 1) * step;
  return [
    for (final (i, start) in starts.indexed)
      math.max(from, math.min(latest, start)) + i * step,
  ];
}

/// When the [entries] of a day were made: a dot for each on the hours of the day, as
/// on the map, and hollow for one that is not on it. Those of one place that follow each
/// other are joined. Under them runs a line for as long
/// as time was tracked, in the colour of its category as along the list.
///
/// A tap or a drag picks the entry nearest to it.
class DayHourStrip extends StatefulWidget {
  const new({
    required this.entries,
    required this.current,
    required this.onPick,
    this.last,
    this.pointed,
    this.onEarlier,
    this.onLater,
    super.key,
  });

  final List<DayLogEntry> entries;
  final String? current;

  /// See [DayFlightControls].
  final String? last;
  final DayLogEntry? pointed;
  final ValueChanged<DayLogEntry> onPick;

  /// The steps from there, for a screen reader.
  final VoidCallback? onEarlier;
  final VoidCallback? onLater;

  @override
  State<DayHourStrip> createState() => _DayHourStripState();
}

class _DayHourStripState extends State<DayHourStrip> {
  final FocusNode _focus = FocusNode();
  bool _isFocused = false;

  /// Under the pointer, which says what it is before it is picked.
  DayLogEntry? _hovered;

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final DayHourStrip(:entries, :current, :onPick) = widget;
    final tokens = context.designTokens;
    final now = entries.firstWhereOrNull((it) => it.id == current);
    String say(DayLogEntry it) => [
      '${formatClock(context, it.at)}, ${dayLogGist(context, it)}',
      // Why its dot is hollow.
      if (it.isTooRough)
        context.messages.dailyOsNextMapRoughPosition
      else if (it.place == null)
        context.messages.dailyOsNextMapNoPosition,
    ].join(' · ');
    final at = entries.indexWhere((it) => it.id == (current ?? widget.last));
    final before = at < 1 ? null : entries[at - 1];
    final after = entries.elementAtOrNull(at + 1);
    final hours = dayStripHours(entries);
    final style = tokens.typography.styles.others.caption.copyWith(
      color: tokens.colors.text.mediumEmphasis,
      fontFeatures: dayFigures,
    );
    final scaler = MediaQuery.textScalerOf(context);
    return Semantics(
      container: true,
      slider: true,
      label: context.messages.dailyOsNextMapHours,
      value: now == null ? context.messages.dailyOsNextMapWholeDay : say(now),
      increasedValue: after == null ? null : say(after),
      decreasedValue: before == null ? null : say(before),
      onIncrease: widget.onLater,
      onDecrease: widget.onEarlier,
      child: SizedBox(
        height:
            TapTargets.minimum -
            tokens.spacing.step2 +
            scaler.scale(tokens.typography.lineHeight.caption),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final labels = [
              for (var hour = hours.from; hour <= hours.to; hour++)
                formatTimelineHourLabel(context, hour),
            ];
            final widest = labels.fold<double>(0, (most, label) {
              final words = TextPainter(
                text: TextSpan(text: label, style: style),
                textDirection: TextDirection.ltr,
                textScaler: scaler,
              )..layout();
              final width = words.width;
              words.dispose();
              return math.max(most, width);
            });
            // Room for the ring and for the label around the first and the last.
            final edge = math.max(
              tokens.spacing.step3 + BorderWidths.emphasis,
              widest / 2,
            );
            double place(int minutes) =>
                edge +
                (minutes - hours.from * 60) /
                    ((hours.to - hours.from) * 60) *
                    (width - 2 * edge);
            final dots = spreadApart(
              [for (final entry in entries) place(_startOf(entry))],
              // Clear of the ring around the one it is at.
              tokens.spacing.step3 +
                  tokens.spacing.step1 +
                  tokens.spacing.step2,
              edge,
              width - edge,
            );
            DayLogEntry? nearestTo(Offset spot) => entries.isEmpty
                ? null
                : entries[minBy(
                    Iterable<int>.generate(entries.length),
                    (i) => (dots[i] - spot.dx).abs(),
                  )!];

            final pointed = _hovered ?? widget.pointed;
            final hovered = pointed == null
                ? -1
                : entries.indexWhere((it) => it.id == pointed.id);
            return MouseRegion(
              cursor: SystemMouseCursors.click,
              onHover: (event) {
                final it = nearestTo(event.localPosition);
                if (it != _hovered) setState(() => _hovered = it);
              },
              onExit: (_) => setState(() => _hovered = null),
              child: FocusableActionDetector(
                focusNode: _focus,
                onShowFocusHighlight: (it) => setState(() => _isFocused = it),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  // The one it is at too: back to it, once the map was moved.
                  onTapUp: (details) {
                    _focus.requestFocus();
                    if (nearestTo(details.localPosition) case final it?) {
                      onPick(it);
                    }
                  },
                  // It says where it is on the way, under a finger too.
                  onHorizontalDragUpdate: (details) {
                    final it = nearestTo(details.localPosition);
                    if (it != _hovered) setState(() => _hovered = it);
                    if (it != null && it.id != current) onPick(it);
                  },
                  onHorizontalDragEnd: (_) => setState(() => _hovered = null),
                  onHorizontalDragCancel: () => setState(() => _hovered = null),
                  child: TweenAnimationBuilder(
                    tween: Tween<double>(
                      end: now == null ? place(hours.from * 60) : dots[at],
                    ),
                    duration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : MotionDurations.medium2,
                    curve: MotionCurves.standard,
                    builder: (context, ring, _) => CustomPaint(
                      size: Size.infinite,
                      painter: DayHourStripPainter(
                        tokens: tokens,
                        style: style,
                        scaler: scaler,
                        ring: now == null ? null : ring,
                        last: now == null && at >= 0 ? dots[at] : null,
                        isFocused: _isFocused,
                        hint: hovered < 0
                            ? null
                            : (at: dots[hovered], words: say(entries[hovered])),
                        marks: [
                          // The one it is at over its neighbours.
                          for (final (i, entry) in [
                            ...entries.indexed.where((it) => it.$2 != now),
                            if (now != null) (at, now),
                          ])
                            (
                              at: dots[i],
                              from: place(_startOf(entry)),
                              to: place(_endOf(entry)),
                              color: entry.kind == .time
                                  ? dayLogColor(context, entry)
                                  : null,
                              isPlaced: entry.place != null,
                            ),
                        ],
                        stays: [
                          // As on the map: to the end of what was tracked there.
                          for (final (i, entry) in entries.indexed)
                            if (entry.place != null)
                              (
                                from: dots[i],
                                to: switch (entries.elementAtOrNull(i + 1)) {
                                  null => place(_endOf(entry)),
                                  final next
                                      when isSameDayMapPlace(next, entry) =>
                                    math.max(
                                      dots[i + 1],
                                      place(_endOf(entry)),
                                    ),
                                  // Never as far as the dot of another place.
                                  _ => math.min(
                                    place(_endOf(entry)),
                                    dots[i + 1] -
                                        tokens.spacing.step2 -
                                        tokens.spacing.step3,
                                  ),
                                },
                              ),
                        ],
                        hours: [
                          for (final (i, label) in labels.indexed)
                            (at: place((hours.from + i) * 60), label: label),
                        ],
                      ),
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

/// The colour of the category of [entry], as along the list.
Color dayLogColor(BuildContext context, DayLogEntry entry) =>
    switch (entry.categoryId) {
      final id? => categoryColorFromHex(cachedCategoryById(id)?.color ?? ''),
      null => context.designTokens.colors.text.mediumEmphasis,
    };

/// A dot on the hours, and from where to where its tracked time goes in which colour:
/// the dot may stand beside its time, where it is crowded.
typedef DayHourMark = ({
  double at,
  double from,
  double to,
  Color? color,
  bool isPlaced,
});

/// Draws the hours of a [DayHourStrip].
class DayHourStripPainter extends CustomPainter {
  const new({
    required this.tokens,
    required this.style,
    required this.scaler,
    required this.ring,
    required this.last,
    required this.isFocused,
    required this.hint,
    required this.marks,
    required this.stays,
    required this.hours,
  });

  final DsTokens tokens;
  final TextStyle style;
  final TextScaler scaler;

  /// Around the one it is at.
  final double? ring;

  /// Where it goes on from the whole day.
  final double? last;

  /// By the keyboard.
  final bool isFocused;

  /// What is under the pointer. The hours make room for it.
  final ({double at, String words})? hint;
  final List<DayHourMark> marks;

  /// From each dot to the end of it, or to the next of the same place.
  final List<({double from, double to})> stays;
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
    if (isFocused) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(0, 0, size.width, TapTargets.minimum),
          Radius.circular(tokens.radii.s),
        ).deflate(BorderWidths.emphasis / 2),
        Paint()
          ..color = tokens.colors.interactive.enabled
          ..style = PaintingStyle.stroke
          ..strokeWidth = BorderWidths.emphasis,
      );
    }
    if (hint == null) _paintHours(canvas, size);
    // Of one tone where they lie on each other.
    final stayed = Path();
    for (final (:from, :to) in stays) {
      if (to > from) {
        stayed.addRect(
          Rect.fromLTRB(
            from,
            y - spacing.step1 / 2,
            to,
            y + spacing.step1 / 2,
          ),
        );
      }
    }
    // The dots have the colour of the map, and tracked time that of its category.
    canvas.drawPath(stayed, Paint()..color = tokens.colors.text.lowEmphasis);
    for (final (at: _, :from, :to, :color, isPlaced: _) in marks) {
      if (color == null) continue;
      canvas.drawLine(
        Offset(from, y + spacing.step5),
        Offset(to, y + spacing.step5),
        Paint()
          ..color = color
          ..strokeWidth = spacing.step2
          ..strokeCap = StrokeCap.round,
      );
    }
    for (final (at: x, from: _, to: _, color: _, :isPlaced) in marks) {
      final at = Offset(x, y);
      canvas
        // Nothing shows through a hollow one.
        ..drawCircle(
          at,
          x == ring ? spacing.step3 + spacing.step1 : dot,
          Paint()..color = tokens.colors.background.level01,
        )
        ..drawCircle(
          at,
          isPlaced ? dot : dot - BorderWidths.emphasis / 2,
          Paint()
            // The one it is at as on the map.
            ..color = x == ring
                ? tokens.colors.text.highEmphasis
                : isPlaced
                ? tokens.colors.interactive.enabled
                : tokens.colors.text.mediumEmphasis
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
    for (final at in [?last, ?hint?.at]) {
      canvas.drawCircle(
        Offset(at, y),
        spacing.step3,
        Paint()
          ..color = tokens.colors.text.mediumEmphasis
          ..style = PaintingStyle.stroke
          ..strokeWidth = BorderWidths.hairline,
      );
    }
    if (hint case (:final at, :final words)) {
      final text = TextPainter(
        text: TextSpan(
          text: words,
          style: style.copyWith(color: tokens.colors.text.highEmphasis),
        ),
        textDirection: TextDirection.ltr,
        textScaler: scaler,
        maxLines: 1,
        ellipsis: '…',
      )..layout(maxWidth: size.width);
      text
        ..paint(
          canvas,
          Offset(
            (at - text.width / 2).clamp(0, size.width - text.width),
            size.height - text.height,
          ),
        )
        ..dispose();
    }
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
      // At its label, where no dot is in front of it.
      final foot = size.height - words[i].height;
      canvas.drawLine(
        Offset(hours[i].at, foot - tokens.spacing.step1),
        Offset(hours[i].at, foot),
        Paint()
          ..color = tokens.colors.decorative.level02
          ..strokeWidth = BorderWidths.hairline,
      );
      words[i].paint(
        canvas,
        Offset(
          hours[i].at - words[i].width / 2,
          size.height - words[i].height,
        ),
      );
    }
    for (final it in words) {
      it.dispose();
    }
  }

  @override
  bool shouldRepaint(DayHourStripPainter oldDelegate) => true;
}

/// The entry a day's map is at with all there is to it, and what can be done with it
/// there: open it, and take a wrong location off it.
class DayFlightEntry extends StatelessWidget {
  const new({
    required this.entry,
    this.others = const [],
    this.isBelow = false,
    this.between,
    this.onChoose,
    super.key,
  });

  final DayLogEntry entry;

  /// All that was recorded at this place, and what asks which of it is meant.
  final List<DayLogEntry> others;
  final VoidCallback? onChoose;

  /// Whether it hangs under its dot.
  final bool isBelow;

  /// Without a place of its own: the last one that has one, and the next.
  final ({DayLogEntry before, DayLogEntry after})? between;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final spacing = tokens.spacing;
    final messages = context.messages;
    final styles = tokens.typography.styles;
    final isPhoto = entry.kind == .photo;
    final caption = styles.others.caption.copyWith(
      color: tokens.colors.text.mediumEmphasis,
    );
    final title = styles.subtitle.subtitle2.copyWith(
      color: tokens.colors.text.highEmphasis,
    );
    void open() => beamToNamed('/journal/${entry.id}');
    final photo = switch (entry.entity) {
      final JournalImage image => Flexible(
        // The button says so to those who cannot see it.
        child: GestureDetector(
          excludeFromSemantics: true,
          onTap: open,
          child: DayPhoto(
            image,
            frame: (photo) => SizedBox.expand(child: photo),
          ),
        ),
      ),
      _ => null,
    };
    return MapPlate(
      radius: tokens.radii.m,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!isBelow) ?photo,
          Row(
            children: [
              // In line with what is below.
              SizedBox(width: spacing.step4),
              Icon(
                dayLogIcon(entry.kind),
                semanticLabel: dayLogKind(context, entry.kind),
                size: tokens.typography.size.subtitle2,
                color: caption.color,
              ),
              SizedBox(width: spacing.step2),
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Semantics(
                        liveRegion: true,
                        label: dayLogGist(context, entry),
                        child: Text.rich(
                          TextSpan(
                            text: formatClock(context, entry.at),
                            children: [
                              if (entry.kind == .time)
                                TextSpan(
                                  text:
                                      ' · ${formatMinutesCompact(entry.tracked.inMinutes)}',
                                  style: caption,
                                ),
                            ],
                          ),
                          softWrap: false,
                          overflow: TextOverflow.fade,
                          style: title.copyWith(fontFeatures: dayFigures),
                        ),
                      ),
                    ),
                    if (others.length > 1) ...[
                      SizedBox(width: spacing.step2),
                      DesignSystemButton(
                        label: messages.conflictPosition(
                          others.indexOf(entry) + 1,
                          others.length,
                        ),
                        onPressed: onChoose,
                        trailingIcon: LottiIcons.expandBoth,
                        variant: DesignSystemButtonVariant.quiet,
                        size: DesignSystemButtonSize.dense,
                        tapTargetSize: MaterialTapTargetSize.padded,
                      ),
                    ],
                  ],
                ),
              ),
              if (entry.savedPlace != null) DayLogPlaceMenu(entry: entry),
              // Of many songs each leads to its own page.
              if (entry.listens.length > 1)
                SizedBox(width: spacing.step4, height: TapTargets.minimum)
              else
                DesignSystemIconAction(
                  // No chevron, which is the next entry here.
                  icon: LottiIcons.openPage,
                  tooltip: messages.dailyOsNextMapOpenEntry,
                  onPressed: open,
                ),
            ],
          ),
          // Under its dot it is held by the plate, not by the photo.
          if (isBelow) ?photo,
          if (entry.task != null ||
              entry.words.isNotEmpty ||
              entry.place == null)
            Flexible(
              flex: isPhoto ? 0 : 1,
              child: SingleChildScrollView(
                padding: EdgeInsets.only(
                  left: spacing.step4,
                  right: spacing.step4,
                  bottom: spacing.step4,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: spacing.step2,
                  children: [
                    if (entry.task case final task?)
                      Text(
                        task.data.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: title,
                      ),
                    if (entry.kind == .listening) ...[
                      Text(dayLogTitle(context, entry), style: caption),
                      DayListens(entry, canFold: false),
                    ] else if (entry.words.isNotEmpty)
                      Text(
                        entry.words,
                        maxLines: isPhoto ? 2 : null,
                        overflow: isPhoto ? TextOverflow.ellipsis : null,
                        style: styles.body.bodySmall.copyWith(
                          color: tokens.colors.text.highEmphasis,
                        ),
                      ),
                    if (entry.place == null && entry.kind != .listening)
                      Text(
                        switch (between) {
                          _ when entry.isTooRough =>
                            messages.dailyOsNextMapRoughPosition,
                          (:final before, :final after) =>
                            messages.dailyOsNextMapNoPositionBetween(
                              formatClock(context, before.at),
                              formatClock(context, after.at),
                            ),
                          null => messages.dailyOsNextMapNoPosition,
                        },
                        style: caption,
                      ),
                  ],
                ),
              ),
            ),
          // What was said before the means to hear it.
          if (entry.entity case final JournalAudio audio)
            Padding(
              padding: EdgeInsets.only(
                left: spacing.step4,
                right: spacing.step4,
                bottom: spacing.step3,
              ),
              child: AudioPlayerWidget(audio),
            ),
        ],
      ),
    );
  }
}

/// What can be done about where [entry] was made.
class DayLogPlaceMenu extends StatelessWidget {
  const new({required this.entry, super.key});

  final DayLogEntry entry;

  @override
  Widget build(BuildContext context) => DesignSystemContextMenuButton(
    items: [
      DesignSystemContextMenuItem(
        label: context.messages.dailyOsNextMapRemovePlace,
        icon: LottiIcons.locationOff,
        isDestructive: true,
        onTap: () => removeDayLogPlace(context, entry),
      ),
    ],
  );
}

/// Deletes where [entry] was made, once that is confirmed. The entry stays.
Future<void> removeDayLogPlace(BuildContext context, DayLogEntry entry) async {
  final messages = context.messages;
  final container = ProviderScope.containerOf(context, listen: false);
  final repository = container.read(journalRepositoryProvider);
  // Their dot stays where it is. Also of a place that is off the map.
  final saved = DayLogEntry(entry.entity);
  final others =
      (container.read(dayLogProvider(entry.at.dayAtMidnight)).value ?? const [])
          .where((it) => it.id != entry.id && isSameDayMapPlace(it, saved))
          .length;
  final isSure = await showConfirmationModal(
    context: context,
    title: messages.dailyOsNextMapRemovePlaceTitle,
    message:
        '${formatClock(context, entry.at)} · ${dayLogGist(context, entry)}\n\n'
        '${[
          messages.dailyOsNextMapRemovePlaceMessage,
          if (others > 0) messages.dailyOsNextMapRemovePlaceOthers(others),
        ].join(' ')}',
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

/// A photo of the day in a [frame] that gives it its size. Nothing where there is none,
/// as while it is yet to be synced.
class DayPhoto extends StatelessWidget {
  const new(this.image, {required this.frame, super.key});

  final JournalImage image;
  final Widget Function(Widget photo) frame;

  @override
  Widget build(BuildContext context) => JournalImageFileResolver(
    image: image,
    builder: (context, resolved) => resolved.hasNothingToShow
        ? const SizedBox.shrink()
        : frame(_ResolvedPhoto(resolved)),
  );
}

/// A photo that is there, decoded no larger than it is shown.
class _ResolvedPhoto extends StatelessWidget {
  const new(this.photo);

  final ResolvedJournalImage photo;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => ThumbHashBackedImage(
      key: ValueKey(photo.path),
      thumbHash: photo.thumbHash,
      image: photo.fileExists
          ? cappedFileImage(
              photo.path,
              size: constraints.biggest.longestSide,
              devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
            )
          : null,
    ),
  );
}
