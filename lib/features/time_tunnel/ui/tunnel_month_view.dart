import 'dart:math' as math;

import 'package:collection/collection.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/theme/breakpoints.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/insights/ui/widgets/insights_format.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_depth.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_month.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_day_panel.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_moment_opening.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_photo.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_quote_player.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// The page of one month. It starts with its events, then has its [chapter], the
/// user's own [notes] on it, what came to an end, what was said, and where the
/// time went.
/// Every memory leads to its original.
class TunnelMonthView extends StatelessWidget {
  const new({
    required this.month,
    required this.isRead,
    required this.isWide,
    required this.goTo,
    required this.chapter,
    required this.notes,
    this.onAll,
    super.key,
  });

  final TunnelMonth month;

  /// Whether all of it has been read: until then it does not say it is empty.
  final bool isRead;

  /// Whether there is room for two columns.
  final bool isWide;
  final TunnelGoTo goTo;
  final Widget chapter;
  final Widget notes;

  /// Goes to all months. Null where they stand beside the page.
  final VoidCallback? onAll;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final spacing = tokens.spacing;
    final messages = context.messages;
    final TunnelMonth(:hero, :events, :ended, :voice, :others, :times) = month;
    final gap = spacing.step6;
    final happened = [
      if (events.isNotEmpty) _Memories(moments: events, goTo: goTo),
      if (month.count == 0 && isRead)
        Text(
          messages.timeTunnelMonthEmpty,
          style: tokens.typography.styles.body.bodyMedium.copyWith(
            color: tokens.colors.text.mediumEmphasis,
          ),
        ),
    ];
    final rest = [
      if (ended != null) _Ended(moment: ended, goTo: goTo),
      if (voice != null) _Voice(moment: voice, goTo: goTo),
      if (others.isNotEmpty)
        _Memories(
          title: messages.timeTunnelMonthOthers,
          moments: others,
          goTo: goTo,
        ),
      if (times.isNotEmpty) _Time(month: month),
    ];
    Widget column(List<Widget> children) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: gap,
      children: children,
    );
    return ListView(
      padding: EdgeInsets.fromLTRB(gap, spacing.step3, gap, gap),
      children: [
        if (onAll case final onAll?)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: DesignSystemButton(
              key: const ValueKey('tunnelMonthsAll'),
              label: messages.timeTunnelAllMonths,
              leadingIcon: LottiIcons.chevronLeft,
              variant: DesignSystemButtonVariant.tertiary,
              alignsLabelToLeadingEdge: true,
              tapTargetSize: MaterialTapTargetSize.padded,
              onPressed: onAll,
            ),
          ),
        Semantics(
          header: true,
          // In large text its name would break in the middle.
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              tunnelMonthName(context, month.month),
              style: tokens.typography.styles.heading.heading1.copyWith(
                color: tokens.colors.text.highEmphasis,
              ),
            ),
          ),
        ),
        SizedBox(height: spacing.step5),
        if (hero != null) ...[
          _Hero(moment: hero, goTo: goTo),
          SizedBox(height: gap),
        ],
        // What is read meanwhile comes in above the notes, which keep the
        // focus of somebody who is typing.
        if (!isWide)
          KeyedSubtree(
            key: const ValueKey('tunnelMonthContent'),
            child: column([
              ...happened,
              KeyedSubtree(
                key: const ValueKey('tunnelMonthChapter'),
                child: chapter,
              ),
              KeyedSubtree(
                key: const ValueKey('tunnelMonthNotes'),
                child: notes,
              ),
              ...rest,
            ]),
          )
        else
          Row(
            key: const ValueKey('tunnelMonthContent'),
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: spacing.step7,
            children: [
              Expanded(
                child: column([
                  ...happened,
                  KeyedSubtree(
                    key: const ValueKey('tunnelMonthChapter'),
                    child: chapter,
                  ),
                  ...rest,
                ]),
              ),
              Expanded(child: notes),
            ],
          ),
      ],
    );
  }
}

/// The heading of a part of a month's page.
class TunnelMonthHeading extends StatelessWidget {
  const new(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    return Semantics(
      header: true,
      child: Text(
        title,
        style: tokens.typography.styles.subtitle.subtitle2.copyWith(
          color: tokens.colors.text.mediumEmphasis,
        ),
      ),
    );
  }
}

/// The strongest event of the month, as wide as the page.
class _Hero extends StatelessWidget {
  const new({required this.moment, required this.goTo});

  final TunnelMoment moment;
  final TunnelGoTo goTo;

  @override
  Widget build(BuildContext context) {
    // Its words lie on the photo, whatever the theme.
    const tokens = dsTokensDark;
    final styles = tokens.typography.styles;
    final quiet = tokens.colors.text.mediumEmphasis;
    return Material(
      color: TunnelSceneHues.space,
      borderRadius: BorderRadius.circular(tokens.radii.l),
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(
        // Large text makes it higher.
        builder: (context, constraints) => ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: math.min(
              constraints.maxWidth * 3 / 4,
              kTaskCoverMaxHeight,
            ),
          ),
          child: Stack(
            fit: StackFit.passthrough,
            children: [
              Positioned.fill(child: TunnelPhoto(path: moment.photoPath!)),
              Align(
                alignment: Alignment.bottomCenter,
                heightFactor: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        TunnelSceneHues.space.withValues(alpha: 0.92),
                        TunnelSceneHues.space.withValues(alpha: 0.72),
                        TunnelSceneHues.space.withValues(alpha: 0),
                      ],
                      stops: const [0, 0.6, 1],
                    ),
                  ),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      tokens.spacing.step5,
                      tokens.spacing.step9,
                      tokens.spacing.step5,
                      tokens.spacing.step5,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          tunnelWhenLine(context, moment),
                          style: styles.others.caption.copyWith(color: quiet),
                        ),
                        Text(
                          moment.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: styles.heading.heading3.copyWith(
                            color: tokens.colors.text.highEmphasis,
                          ),
                        ),
                        if (moment.cue.isNotEmpty)
                          Text(
                            moment.cue,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: styles.body.bodySmall.copyWith(color: quiet),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: _Tap(moment: moment, goTo: goTo),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Leads to the original of [moment], over what lies below it.
class _Tap extends StatelessWidget {
  const new({required this.moment, required this.goTo});

  final TunnelMoment moment;
  final TunnelGoTo goTo;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: tunnelMomentLabel(context, moment),
    child: Material(
      type: MaterialType.transparency,
      child: InkWell(onTap: goTo(tunnelOriginalPath(moment))),
    ),
  );
}

/// Memories one below the other. Of many it shows the strongest, and the rest
/// when asked.
class _Memories extends StatefulWidget {
  const new({required this.moments, required this.goTo, this.title});

  final String? title;
  final List<TunnelMoment> moments;
  final TunnelGoTo goTo;

  @override
  State<_Memories> createState() => _MemoriesState();
}

class _MemoriesState extends State<_Memories> {
  static const int _most = 5;
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final moments = widget.moments;
    // One more takes no more room than the way to it would.
    final isCut = !_all && moments.length > _most + 1;
    final strongest = isCut
        ? moments
              .sorted(
                (a, b) => tunnelMomentRank(b).compareTo(tunnelMomentRank(a)),
              )
              .take(_most)
              .toSet()
        : const <TunnelMoment>{};
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.title case final title?)
          Padding(
            padding: EdgeInsets.only(bottom: tokens.spacing.step2),
            child: TunnelMonthHeading(title),
          ),
        for (final moment in moments)
          if (!isCut || strongest.contains(moment))
            _MemoryRow(
              key: ValueKey(moment.id),
              moment: moment,
              goTo: widget.goTo,
            ),
        if (isCut)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: DesignSystemButton(
              label: context.messages.relationshipAboutShowAll(moments.length),
              variant: DesignSystemButtonVariant.tertiary,
              alignsLabelToLeadingEdge: true,
              tapTargetSize: MaterialTapTargetSize.padded,
              onPressed: () => setState(() => _all = true),
            ),
          ),
      ],
    );
  }
}

class _MemoryRow extends StatelessWidget {
  const new({required this.moment, required this.goTo, super.key});

  final TunnelMoment moment;
  final TunnelGoTo goTo;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final spacing = tokens.spacing;
    final styles = tokens.typography.styles;
    final caption = styles.others.caption.copyWith(
      color: tokens.colors.text.mediumEmphasis,
    );
    final checkIn = moment.checkIn;
    final icon = Icon(
      switch (checkIn) {
        null when moment.isSummary => LottiIcons.folder,
        null => LottiIcons.eventConfirmed,
        _ when checkIn.recording != null => LottiIcons.voice,
        _ => LottiIcons.note,
      },
      color: tokens.colors.text.mediumEmphasis,
    );
    return MergeSemantics(
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: goTo(tunnelOriginalPath(moment)),
          borderRadius: BorderRadius.circular(tokens.radii.m),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: spacing.step2),
            child: Row(
              spacing: spacing.step4,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(tokens.radii.m),
                  child: ColoredBox(
                    color: tokens.colors.background.level02,
                    child: SizedBox(
                      width: spacing.step12,
                      height: spacing.step10,
                      child: switch (moment.photoPath) {
                        final path? => TunnelPhoto(path: path, missing: icon),
                        null => icon,
                      },
                    ),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(tunnelWhenLine(context, moment), style: caption),
                      Text(
                        moment.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: styles.subtitle.subtitle2.copyWith(
                          color: tokens.colors.text.highEmphasis,
                        ),
                      ),
                      if (moment.cue.isNotEmpty)
                        Text(
                          moment.cue,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: caption,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The trip or project that came to an end, with what became of it.
class _Ended extends StatelessWidget {
  const new({required this.moment, required this.goTo});

  final TunnelMoment moment;
  final TunnelGoTo goTo;

  static const int _mostLines = 5;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final styles = tokens.typography.styles;
    final quiet = tokens.colors.text.mediumEmphasis;
    final body = moment.body ?? moment.cue;
    return MergeSemantics(
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: goTo(tunnelOriginalPath(moment)),
          borderRadius: BorderRadius.circular(tokens.radii.m),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: tokens.spacing.step2,
            children: [
              Text(
                tunnelWhenLine(context, moment),
                style: styles.others.caption.copyWith(color: quiet),
              ),
              Text(
                moment.title,
                style: styles.subtitle.subtitle1.copyWith(
                  color: tokens.colors.text.highEmphasis,
                ),
              ),
              if (body.isNotEmpty)
                Text(
                  body,
                  maxLines: _mostLines,
                  overflow: TextOverflow.ellipsis,
                  style: styles.body.bodyMedium.copyWith(color: quiet),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The owner's own words, to be heard as they were said.
class _Voice extends StatelessWidget {
  const new({required this.moment, required this.goTo});

  final TunnelMoment moment;
  final TunnelGoTo goTo;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final styles = tokens.typography.styles;
    final recording = moment.checkIn!.recording!;
    final highlight = recording.data.highlight;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: tokens.spacing.step4,
      children: [
        if (TunnelQuotePlayer.canPlay(highlight))
          TunnelQuotePlayer(recording: recording, highlight: highlight!),
        Expanded(
          child: MergeSemantics(
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: goTo(tunnelOriginalPath(moment)),
                borderRadius: BorderRadius.circular(tokens.radii.m),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: tokens.spacing.step2,
                  children: [
                    Text(
                      '“${moment.checkIn!.quote}”',
                      style: styles.body.bodyMedium.copyWith(
                        color: tokens.colors.text.highEmphasis,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                    Text(
                      tunnelWhenLine(context, moment),
                      style: styles.others.caption.copyWith(
                        color: tokens.colors.text.mediumEmphasis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Where the time of the month went.
class _Time extends StatelessWidget {
  const new({required this.month});

  final TunnelMonth month;

  @override
  Widget build(BuildContext context) {
    final messages = context.messages;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: context.designTokens.spacing.step3,
      children: [
        TunnelMonthHeading(
          '${messages.timeTunnelMonthTime}, '
          '${messages.timeTunnelTracked(formatDurationCompact(month.seconds))}',
        ),
        TunnelTimeBar(times: month.times),
        TunnelTimeLegend(times: month.times),
      ],
    );
  }
}
