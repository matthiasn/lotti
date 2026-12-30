import 'dart:math' as math;

import 'package:flutter/semantics.dart';
import 'package:intl/intl.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/insights/ui/widgets/insights_format.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_moments.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_rest.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_scene.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_check_in.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_moment_opening.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_photo.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_post_actions.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_quote_player.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// The room a row beside the large card needs and wants at the text size of
/// [context].
({double least, double full}) tunnelRowHeights(BuildContext context) {
  const tokens = dsTokensDark;
  final line = _captionLine(context);
  final padding = 2 * tokens.spacing.step3;
  return (
    least: math.max(kMinInteractiveDimension, padding + 2 * line),
    // Its heading and three lines.
    full: math.max(tokens.spacing.step11, padding + 4 * line),
  );
}

double _captionLine(BuildContext context) =>
    MediaQuery.textScalerOf(context)
        .scale(dsTokensDark.typography.size.caption) *
    dsTokensDark.typography.styles.others.caption.height!;

/// How many lines of captions fit into a small card of [height].
int _linesIn(BuildContext context, double height) =>
    ((height - 2 * dsTokensDark.spacing.step3 + 1) / _captionLine(context))
        .floor();

/// What the large card says about one memory.
class TunnelRestWords {
  new(BuildContext context, TunnelScene scene, this.placed, {this.action})
    : when =
          '${_whenLine(context, placed.moment)} · '
          '${tunnelDistance(context, placed.tau)}',
      voice = tunnelVoiceOf(scene, placed) {
    final moment = placed.moment;
    final quote = voice?.quote;
    final isSaid = moment.checkIn != null;
    title = isSaid && quote != null ? '“$quote”' : moment.title;
    isQuote = isSaid && quote != null;
    cue = isSaid ? '' : moment.cue;
    said = isSaid
        ? canPlay
              ? context.messages.timeTunnelOwnWords
              : null
        : quote != null
        ? '“$quote”'
        : voice?.words;
  }

  final TunnelPlacedMoment placed;

  /// What a post can become, under its words.
  final TunnelPostAction? action;
  final String when;
  final TunnelCheckIn? voice;
  late final String title;
  late final bool isQuote;
  late final String cue;

  /// The owner's own words beside their player, or what stands for them.
  late final String? said;

  bool get canPlay =>
      TunnelQuotePlayer.canPlay(voice?.recording?.data.highlight);

  static const int _whenLines = 2;
  static const int _titleLines = 3;
  static const int _cueLines = 3;
  static const int _saidLines = 3;

  static final TextStyle _whenStyle = dsTokensDark
      .typography
      .styles
      .others
      .caption
      .copyWith(color: dsTokensDark.colors.text.mediumEmphasis);
  TextStyle get _titleStyle =>
      dsTokensDark.typography.styles.heading.heading3.copyWith(
        color: dsTokensDark.colors.text.highEmphasis,
        fontStyle: isQuote ? FontStyle.italic : null,
      );
  static final TextStyle _cueStyle = dsTokensDark
      .typography
      .styles
      .body
      .bodyMedium
      .copyWith(color: dsTokensDark.colors.text.mediumEmphasis);
  TextStyle get _saidStyle =>
      dsTokensDark.typography.styles.body.bodySmall.copyWith(
        color: dsTokensDark.colors.text.highEmphasis,
        fontStyle: voice?.quote != null && placed.moment.checkIn == null
            ? FontStyle.italic
            : null,
      );

  static EdgeInsets get _padding => EdgeInsets.symmetric(
    horizontal: dsTokensDark.spacing.step5,
    vertical: dsTokensDark.spacing.step4,
  );
  static double get _gap => dsTokensDark.spacing.step2;
  static double get _beside => dsTokensDark.spacing.step4;

  /// How high the words are at [width], so that the layout can give them their
  /// room before anything else.
  double heightAt(BuildContext context, double width) {
    final inside = width - _padding.horizontal;
    double of(String text, TextStyle style, int lines, double width) {
      final painter = TextPainter(
        text: TextSpan(
          text: text,
          style: DefaultTextStyle.of(context).style.merge(style),
        ),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        locale: Localizations.maybeLocaleOf(context),
        maxLines: lines,
        ellipsis: '…',
      )..layout(maxWidth: math.max(0, width));
      final height = painter.height;
      painter.dispose();
      return height;
    }

    var height = _padding.vertical + of(when, _whenStyle, _whenLines, inside);
    height += _gap + of(title, _titleStyle, _titleLines, inside);
    if (cue.isNotEmpty) height += _gap + of(cue, _cueStyle, _cueLines, inside);
    if (said case final said?) {
      final button = dsTokensDark.spacing.step9;
      final words = of(
        said,
        _saidStyle,
        _saidLines,
        inside - (canPlay ? button + _beside : 0),
      );
      height += _gap + (canPlay ? math.max(button, words) : words);
    }
    if (action != null) {
      final label = MediaQuery.textScalerOf(
        context,
      ).scale(dsTokensDark.typography.lineHeight.subtitle2);
      height +=
          _gap +
          math.max(
            kMinInteractiveDimension,
            label + 2 * dsTokensDark.spacing.step3,
          );
    }
    return height;
  }

  /// All of it, for a screen reader.
  String get spoken => [title, when, if (cue.isNotEmpty) cue, ?said].join('\n');

  /// The words, which a screen reader finds in [spoken]: only the player is
  /// something of its own, and what a post can become.
  Widget build(BuildContext context) {
    Widget line(String text, TextStyle style, int lines) => ExcludeSemantics(
      child: Text(
        text,
        style: style,
        maxLines: lines,
        overflow: TextOverflow.ellipsis,
      ),
    );
    return Padding(
      padding: _padding,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: _gap,
        children: [
          line(when, _whenStyle, _whenLines),
          line(title, _titleStyle, _titleLines),
          if (cue.isNotEmpty) line(cue, _cueStyle, _cueLines),
          if (said case final said?)
            Row(
              spacing: _beside,
              children: [
                if (canPlay)
                  TunnelQuotePlayer(
                    recording: voice!.recording!,
                    highlight: voice!.recording!.data.highlight!,
                  ),
                Expanded(child: line(said, _saidStyle, _saidLines)),
              ],
            ),
          if (action case (:final label, :final onTap)?)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: DesignSystemButton(
                key: const ValueKey('timeTunnelPostAction'),
                label: label,
                leadingIcon: LottiIcons.addEvent,
                variant: DesignSystemButtonVariant.tertiary,
                alignsLabelToLeadingEdge: true,
                tapTargetSize: MaterialTapTargetSize.padded,
                onPressed: onTap,
              ),
            ),
        ],
      ),
    );
  }

  /// The date and how far back it is. What ran for a while says first how
  /// long, and a check-in what it is about.
  static String _whenLine(BuildContext context, TunnelMoment moment) {
    final locale = Localizations.localeOf(context).toString();
    final line = tunnelWhenLine(context, moment);
    return moment.isPerson || moment.isSummary
        ? [
            line,
            if (moment.isSummary && !moment.isPerson)
              DateFormat.yMMMd(locale).format(moment.at),
          ].join(' · ')
        : moment.checkIn != null
        ? line
        : DateFormat.yMMMEd(locale).format(moment.at);
  }
}

/// The large card of the memory in focus: its photo, and its words, which
/// always have their room. A tap opens it, a long press keeps it quiet.
class TunnelRestCard extends StatelessWidget {
  const new({
    required this.words,
    required this.layout,
    required this.onOpen,
    required this.onQuiet,
    this.chosen = false,
    super.key,
  });

  final TunnelRestWords words;
  final TunnelRestLayout layout;

  final VoidCallback onOpen;
  final VoidCallback onQuiet;

  /// Whether the keyboard has picked it: it wears a ring.
  final bool chosen;

  @override
  Widget build(BuildContext context) {
    const tokens = dsTokensDark;
    final moment = words.placed.moment;
    final radius = BorderRadius.circular(tokens.radii.m);
    final photo = layout.photo;
    final parts = [
      if (photo != null)
        SizedBox.fromSize(
          size: photo.size,
          child: ExcludeSemantics(child: TunnelPhoto(path: moment.photoPath!)),
        ),
      Expanded(
        child: Center(
          // Only on a very small screen, or with very large text, is there
          // anything to scroll.
          child: SingleChildScrollView(
            child: words.build(context),
          ),
        ),
      ),
    ];
    return Semantics(
      container: true,
      explicitChildNodes: true,
      button: true,
      label: words.spoken,
      onTap: onOpen,
      customSemanticsActions: moment.canMark
          ? {
              CustomSemanticsAction(
                label: context.messages.timeTunnelKeepQuiet,
              ): onQuiet,
            }
          : null,
      child: GestureDetector(
        onTap: onOpen,
        onLongPress: moment.canMark ? onQuiet : null,
        excludeFromSemantics: true,
        child: Container(
          clipBehavior: Clip.antiAlias,
          foregroundDecoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(
              color: chosen
                  ? tokens.colors.interactive.enabled
                  : photo != null
                  ? tokens.colors.decorative.level01
                  : words.placed.color.withValues(alpha: 0.55),
              width: chosen ? tokens.spacing.step1 : 1,
            ),
          ),
          decoration: BoxDecoration(
            color: tokens.colors.background.level01,
            borderRadius: radius,
          ),
          child: layout.isWide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: parts,
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: parts,
                ),
        ),
      ),
    );
  }
}

/// The glass the small cards around the large one share.
class _Small extends StatelessWidget {
  const new({
    required this.child,
    required this.alignment,
    this.photo,
    this.onTap,
  });

  final Widget child;
  final Alignment alignment;
  final String? photo;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    const tokens = dsTokensDark;
    final radius = BorderRadius.circular(tokens.radii.m);
    final padded = Padding(
      padding: EdgeInsets.symmetric(
        horizontal: tokens.spacing.step4,
        vertical: tokens.spacing.step3,
      ),
      // As many lines as fit are asked for; a fraction of a pixel may not.
      child: OverflowBox(
        minHeight: 0,
        maxHeight: double.infinity,
        alignment: alignment,
        child: child,
      ),
    );
    return Material(
      color: tokens.colors.background.level01.withValues(alpha: 0.86),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: tokens.colors.decorative.level02),
      ),
      child: InkWell(
        onTap: onTap,
        child: photo == null
            ? padded
            : Stack(
                fit: StackFit.expand,
                children: [
                  TunnelPhoto(path: photo!),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [
                          TunnelSceneHues.space.withValues(alpha: 0.94),
                          TunnelSceneHues.space.withValues(alpha: 0.88),
                          TunnelSceneHues.space.withValues(alpha: 0.12),
                        ],
                        stops: const [0, 0.55, 1],
                      ),
                    ),
                  ),
                  padded,
                ],
              ),
      ),
    );
  }
}

/// A memory just before or after the one in focus. A tap flies to it.
class TunnelNeighbourCard extends StatelessWidget {
  const new({
    required this.placed,
    required this.isBefore,
    required this.showsYear,
    required this.height,
    required this.onTap,
    super.key,
  });

  final TunnelPlacedMoment placed;
  final bool isBefore;

  /// Whether it is of another year than the memory in focus.
  final bool showsYear;
  final double height;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const tokens = dsTokensDark;
    final caption = tokens.typography.styles.others.caption;
    final moment = placed.moment;
    final locale = Localizations.localeOf(context).toString();
    final quote = moment.checkIn?.quote;
    final title = quote == null ? moment.title : '“$quote”';
    final lines = _linesIn(context, height) - 1;
    final label = tunnelMomentLabel(context, moment);
    return Semantics(
      container: true,
      button: true,
      label: isBefore
          ? context.messages.timeTunnelBefore(label)
          : context.messages.timeTunnelAfter(label),
      onTap: onTap,
      excludeSemantics: true,
      child: _Small(
        photo: moment.photoPath,
        onTap: onTap,
        alignment: Alignment.bottomCenter,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              spacing: tokens.spacing.step2,
              children: [
                _Dot(color: placed.color),
                Expanded(
                  child: Text(
                    [
                      tunnelWhenLine(context, moment),
                      if (showsYear) DateFormat.y(locale).format(moment.at),
                    ].join(', '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: caption.copyWith(
                      color: tokens.colors.text.mediumEmphasis,
                    ),
                  ),
                ),
              ],
            ),
            Text(
              title,
              maxLines: lines.clamp(1, 2),
              overflow: TextOverflow.ellipsis,
              style: caption.copyWith(
                color: tokens.colors.text.highEmphasis,
                fontWeight: tokens.typography.weight.semiBold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const new({required this.color});

  final Color? color;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: color ?? dsTokensDark.colors.text.lowEmphasis,
      shape: BoxShape.circle,
    ),
    child: SizedBox.square(dimension: dsTokensDark.spacing.step3),
  );
}

/// The hours of the week the memory in focus is in: all of them, and the
/// categories that took the most, as many as there is room for.
class TunnelWeekCard extends StatelessWidget {
  const new({required this.times, required this.height, super.key});

  /// The most first.
  final List<TunnelTime> times;
  final double height;

  @override
  Widget build(BuildContext context) {
    const tokens = dsTokensDark;
    final caption = tokens.typography.styles.others.caption;
    final quiet = caption.copyWith(color: tokens.colors.text.mediumEmphasis);
    final strong = caption.copyWith(
      color: tokens.colors.text.highEmphasis,
      fontWeight: tokens.typography.weight.semiBold,
    );
    final total = formatDurationCompact(
      times.fold(0, (sum, time) => sum + time.seconds),
    );
    Text name(String text, TextStyle style) => Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: style,
    );
    Widget row(Widget name, String hours) => Row(
      spacing: tokens.spacing.step2,
      children: [
        Expanded(child: name),
        Text(hours, style: quiet),
      ],
    );
    return MergeSemantics(
      child: _Small(
        alignment: Alignment.topCenter,
        child: LayoutBuilder(
          builder: (context, constraints) {
            // A name says more than its hours where there is no room for both.
            final isNarrow =
                constraints.maxWidth <
                MediaQuery.textScalerOf(context).scale(_leastWidth);
            final title = name(context.messages.timeTunnelThatWeek, quiet);
            final lines = _linesIn(context, height) - (isNarrow ? 2 : 1);
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (times.isEmpty) ...[
                  title,
                  name(context.messages.timeTunnelNothingTracked, strong),
                ] else if (isNarrow) ...[
                  title,
                  name(total, strong),
                ] else
                  row(title, total),
                for (final time in times.take(lines.clamp(0, 3)))
                  _named(
                    name(
                      time.category?.name ??
                          context.messages.insightsUncategorized,
                      strong,
                    ),
                    time,
                    isNarrow ? null : row,
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  static const double _leastWidth = 132;

  Widget _named(
    Widget name,
    TunnelTime time,
    Widget Function(Widget name, String hours)? row,
  ) {
    final named = Row(
      spacing: dsTokensDark.spacing.step2,
      children: [
        _Dot(color: time.category?.color),
        Expanded(child: name),
      ],
    );
    return row == null
        ? named
        : row(named, formatDurationCompact(time.seconds));
  }
}

/// Where older memories would be, once there are none: the day of the first
/// entry, and the way back.
class TunnelBeginsCard extends StatelessWidget {
  const new({required this.day, required this.onHome, super.key});

  final DateTime day;
  final VoidCallback onHome;

  @override
  Widget build(BuildContext context) {
    const tokens = dsTokensDark;
    final styles = tokens.typography.styles;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: _Small(
        alignment: Alignment.center,
        child: Row(
          spacing: tokens.spacing.step3,
          children: [
            Expanded(
              child: MergeSemantics(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.messages.timeTunnelBegins,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: styles.subtitle.subtitle2.copyWith(
                        color: tokens.colors.text.highEmphasis,
                      ),
                    ),
                    Text(
                      context.messages.timeTunnelFirstEntry(
                        DateFormat.yMMMMd(
                          Localizations.localeOf(context).toString(),
                        ).format(day),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: styles.others.caption.copyWith(
                        color: tokens.colors.text.mediumEmphasis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            DesignSystemButton(
              label: context.messages.timeTunnelBackToToday,
              variant: DesignSystemButtonVariant.outlined,
              tapTargetSize: MaterialTapTargetSize.padded,
              onPressed: onHome,
            ),
          ],
        ),
      ),
    );
  }
}
