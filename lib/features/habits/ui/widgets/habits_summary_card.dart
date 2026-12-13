import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/design_system/components/celebration/completion_glow.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/design_system/theme/ds_surface_elevation.dart';
import 'package:lotti/features/design_system/theme/typography_helpers.dart';
import 'package:lotti/features/habits/state/habits_controller.dart';
import 'package:lotti/features/habits/state/habits_state.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/widgets/celebration/celebration_preferences_controller.dart';
import 'package:material_ui/material_ui.dart';

/// The summary KPI card at the top of the Habits tab — the analogue of the
/// Time Analysis "TOTAL" card. It answers "how am I doing today?" at a glance:
/// the day's completion as a fraction plus a progress bar (numeric *and*
/// visual, so it reads for low-vision users), and the longest active streak.
///
/// It is titled like the cards it shares a page with (Consistency,
/// Completion rate), and the streak sits on the title's line at the card's
/// far edge, so the card is a title, the day's number and its bar.
///
/// The streak counts were computed by [HabitsController] but never rendered
/// before this card; surfacing "don't break the chain" makes the habit loop's
/// reward visible, which is the whole point of a habits surface.
class HabitsSummaryCard extends ConsumerStatefulWidget {
  const new({
    this.visibleHabitIds,
    this.doneHabitIds,
    this.outcomeCaption,
    this.streakCounts,
    super.key,
  });

  /// When set, the fraction and progress bar count only these habit ids —
  /// the unified Goals page passes today's RECORDABLE definitions so a habit
  /// whose activeFrom/activeUntil window excludes today (hidden from every
  /// row on that surface) cannot inflate the "to go" tally with a habit the
  /// user can neither see nor record. Null (the Habits tab) keeps the full
  /// definition count.
  final Set<String>? visibleHabitIds;

  /// When set, "done" counts these ids instead of the controller's
  /// `completedToday` — the unified Goals page passes its success-only set,
  /// so only successful days contribute to progress. Null (the Habits tab) keeps the broader handled-today count.
  final Set<String>? doneHabitIds;

  /// Scoped breakdown when today's recorded outcomes include skips or misses.
  /// The same text is used for the live announcement.
  final String? outcomeCaption;

  /// When set, the streak badge shows these counts instead of the
  /// controller-wide ones — the unified Goals page derives them from the
  /// per-habit streaks of its RECORDABLE definitions, so a hidden
  /// out-of-window habit's streak cannot be advertised beside totals
  /// computed from a different set. Null (the Habits tab) keeps the
  /// controller-wide counts.
  final ({int short, int long})? streakCounts;

  @override
  ConsumerState<HabitsSummaryCard> createState() => _HabitsSummaryCardState();
}

class _HabitsSummaryCardState extends ConsumerState<HabitsSummaryCard>
    with SingleTickerProviderStateMixin {
  /// A grander one-shot glow when the *last* habit of the day is logged — the
  /// peak reward, held back to ~350ms so it lands as the closing "exhale" after
  /// the habit's own row beat rather than firing simultaneously. The glow reads
  /// off a window of this timeline (see [build]); it rests at 0 (no glow) and
  /// runs to 1 once the day flips to fully complete.
  late final AnimationController _allDoneFlash = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  );

  /// The glow only shows after this fraction of the timeline — the ~350ms delay
  /// that makes the day-done flourish read as caused by the final completion.
  static const _allDoneGlowStart = 0.27;

  bool _isAllDone(HabitsState state) {
    final (total, done) = _counts(state);
    return total > 0 && done >= total;
  }

  /// Whether every habit newly done in [next] was written by the
  /// auto-completion engine today — read from the persisted state, so a
  /// completion that arrived through sync or was loaded after a restart is
  /// recognised the same as one this instance wrote.
  bool _completedByEngine(HabitsState? previous, HabitsState next) {
    final newlyDone = next.completedToday.difference(
      previous?.completedToday ?? const {},
    );
    if (newlyDone.isEmpty) return false;
    return next.autoCompletedToday.keys.toSet().containsAll(newlyDone);
  }

  /// The (total, done) pair under the optional [HabitsSummaryCard
  /// .visibleHabitIds] scope.
  (int, int) _counts(HabitsState state) {
    final filter = widget.visibleHabitIds;
    final doneSet = widget.doneHabitIds ?? state.completedToday;
    if (filter == null) {
      return (state.habitDefinitions.length, doneSet.length);
    }
    final total = state.habitDefinitions
        .where((habit) => filter.contains(habit.id))
        .length;
    final done = doneSet.where(filter.contains).length;
    return (total, done);
  }

  @override
  void dispose() {
    _allDoneFlash.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;

    // Fire the all-done flourish only on the transition into a fully-complete
    // day, never on a card that opens already complete. The achievement is also
    // announced to screen readers by the live region in _DoneFraction. The glow
    // plays either way; under reduced motion it holds a fixed size and only
    // fades (see the builder below).
    // A day the auto-completion engine finished is not the user's own
    // achievement: when every habit that just became done was checked off
    // from data, the flourish stays quiet (the notification covers it).
    ref.listen(habitsControllerProvider, (previous, next) {
      if ((previous == null || !_isAllDone(previous)) &&
          _isAllDone(next) &&
          ref.read(celebrationPreferencesProvider).habits &&
          !_completedByEngine(previous, next)) {
        _allDoneFlash.forward(from: 0);
      }
    });

    final state = ref.watch(habitsControllerProvider);
    final (total, done) = _counts(state);
    // A SCOPED card with nothing in scope renders nothing: "0 / 0 · All done
    // today" would present an achievement where there was nothing recordable
    // (every definition outside today's active window). The unscoped Habits
    // tab keeps its zero-state card.
    if (widget.visibleHabitIds != null && total == 0) {
      return const SizedBox.shrink();
    }
    final fraction = total == 0 ? 0.0 : (done / total).clamp(0.0, 1.0);

    final card = DecoratedBox(
      decoration: BoxDecoration(
        color: dsCardSurface(context),
        borderRadius: BorderRadius.circular(tokens.radii.m),
        border: Border.all(color: tokens.colors.decorative.level01),
      ),
      child: Padding(
        padding: EdgeInsets.all(tokens.spacing.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // A full-width Wrap, not a Row: on narrow cards, longer locales
            // or large text scales the streak pill drops under the fraction
            // instead of squeezing it into an overflow. While it fits, it
            // stands at the top of the far edge, level with the title.
            SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: tokens.spacing.step4,
                runSpacing: tokens.spacing.step2,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        messages.habitsDoneTodayLabel,
                        style: tokens.typography.styles.subtitle.subtitle1
                            .copyWith(color: tokens.colors.text.highEmphasis),
                      ),
                      SizedBox(height: tokens.spacing.step2),
                      _DoneFraction(
                        done: done,
                        total: total,
                        outcomeCaption: widget.outcomeCaption,
                      ),
                    ],
                  ),
                  _StreakBadge(
                    shortStreakCount:
                        widget.streakCounts?.short ?? state.shortStreakCount,
                    longStreakCount:
                        widget.streakCounts?.long ?? state.longStreakCount,
                  ),
                ],
              ),
            ),
            SizedBox(height: tokens.spacing.step4),
            _ProgressBar(fraction: fraction),
          ],
        ),
      ),
    );

    return Stack(
      clipBehavior: Clip.none,
      children: [
        // A soft accent glow that blooms around the card behind it — the peak
        // all-done reward. Behind the (opaque) card so only the halo shows.
        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: _allDoneFlash,
              builder: (context, _) {
                final c = _allDoneFlash.value;
                if (c <= _allDoneGlowStart || c >= 1) {
                  return const SizedBox.shrink();
                }
                // Remap the late window to a full 0→1 bloom.
                final v = (c - _allDoneGlowStart) / (1 - _allDoneGlowStart);
                return CompletionGlow(
                  key: const ValueKey('habit-all-done-flash'),
                  value: v,
                  staticGlow: reduceMotion,
                );
              },
            ),
          ),
        ),
        card,
      ],
    );
  }
}

/// The day's headline: the *completed* count carries the accent ink (the win
/// the eye should land on) shown as a fraction "{done} / {total}" so the big
/// numeral can't be misread, with a gain-framed caption beneath — "{n} to go",
/// or "All done today" when finished — so an unfinished morning reads as
/// momentum, not failure. Caption on its own line so it never collides with the
/// headline number's baseline.
class _DoneFraction extends StatelessWidget {
  const new({
    required this.done,
    required this.total,
    required this.outcomeCaption,
  });

  final String? outcomeCaption;

  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final remaining = (total - done).clamp(0, total);
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final caption =
        outcomeCaption ??
        (remaining == 0
            ? messages.habitsAllDoneToday
            : messages.habitsToGoCount(remaining));

    // Screen readers get one stable, live-updating sentence ("3 of 3. All done
    // today") instead of the tweening per-frame digits, which are excluded.
    return Semantics(
      liveRegion: true,
      label: '$done / $total. $caption',
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              // As wide as the numerals: a row that took the whole card
              // left the streak no room beside the fraction, so it always
              // dropped under it.
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                // Count up to the new total when a habit is completed, so the
                // win is felt at the moment of the tap rather than snapping.
                TweenAnimationBuilder<double>(
                  tween: Tween<double>(end: done.toDouble()),
                  duration: reduceMotion
                      ? Duration.zero
                      : const Duration(milliseconds: 500),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, _) => Text(
                    '${value.round()}',
                    style: calmDisplayStyle(
                      tokens,
                      color: tokens.colors.interactive.enabled,
                    ),
                  ),
                ),
                SizedBox(width: tokens.spacing.step2),
                Text(
                  '/ $total',
                  style: tokens.typography.styles.subtitle.subtitle1.copyWith(
                    color: tokens.colors.text.lowEmphasis,
                  ),
                ),
              ],
            ),
            Text(
              caption,
              style: tokens.typography.styles.body.bodySmall.copyWith(
                // The all-done caption carries the accent ink so finishing the
                // day reads as a distinct reward state, not just another count.
                color: remaining == 0
                    ? tokens.colors.interactive.enabled
                    : tokens.colors.text.mediumEmphasis,
                fontWeight: remaining == 0
                    ? tokens.typography.weight.semiBold
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Longest active streak as a flame chip, or an encouraging nudge when no
/// streak is running yet. Prefers the 7-day streak (the bigger win) and falls
/// back to the 3-day one.
class _StreakBadge extends StatelessWidget {
  const new({
    required this.shortStreakCount,
    required this.longStreakCount,
  });

  final int shortStreakCount;
  final int longStreakCount;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;

    final hasStreak = longStreakCount > 0 || shortStreakCount > 0;
    final label = longStreakCount > 0
        ? messages.habitsStreakLongCount(longStreakCount)
        : shortStreakCount > 0
        ? messages.habitsStreakShortCount(shortStreakCount)
        : messages.habitsStartStreakToday;

    final accent = hasStreak
        ? tokens.colors.interactive.enabled
        : tokens.colors.text.lowEmphasis;

    // A quiet pill anchors the streak as a deliberate badge rather than text
    // floating in the card's corner. It sizes to its content (one line) and the
    // done-fraction takes the remaining width, so the label never wraps.
    return Container(
      decoration: BoxDecoration(
        color: tokens.colors.decorative.level01,
        borderRadius: BorderRadius.circular(tokens.radii.badgesPills),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: tokens.spacing.step3,
        vertical: tokens.spacing.step2,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            LottiIcons.streak,
            size: tokens.spacing.step5,
            color: accent,
          ),
          SizedBox(width: tokens.spacing.step2),
          // Flexible: a long translation or a large text scale on a narrow
          // phone must wrap inside the pill rather than overflow it.
          Flexible(
            child: Text(
              label,
              style: tokens.typography.styles.body.bodySmall.copyWith(
                color: tokens.colors.text.mediumEmphasis,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Token-styled day-progress bar: a quiet track with an accent fill at the
/// completion fraction. The fill eases to its new width when a habit is logged,
/// so progress is *felt* advancing rather than jumping. Pure design-system
/// colours and radii — no new tokens.
class _ProgressBar extends StatelessWidget {
  const new({required this.fraction});

  final double fraction;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    return ClipRRect(
      borderRadius: BorderRadius.circular(tokens.radii.xs),
      child: Stack(
        children: [
          Container(
            height: tokens.spacing.step3,
            color: tokens.colors.decorative.level01,
          ),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(end: fraction),
            duration: reduceMotion
                ? Duration.zero
                : const Duration(milliseconds: 500),
            curve: Curves.easeOutCubic,
            builder: (context, value, child) => FractionallySizedBox(
              widthFactor: value.clamp(0.0, 1.0),
              child: child,
            ),
            child: Container(
              height: tokens.spacing.step3,
              decoration: BoxDecoration(
                color: tokens.colors.interactive.enabled,
                borderRadius: BorderRadius.circular(tokens.radii.xs),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
