import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:intl/intl.dart';
import 'package:lotti/classes/audio_highlight.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/classes/tunnel_view.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/chips/design_system_chip.dart';
import 'package:lotti/features/design_system/theme/design_system_theme.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_moments.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_check_in.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_check_in_words.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_photo.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_post_actions.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_trail.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/utils/platform.dart';
import 'package:lotti/widgets/markdown/agent_markdown_view.dart';
import 'package:material_ui/material_ui.dart';

/// Turns the card of [placed] to face the reader: its full text, and the
/// two marks: that it mattered, or that it is to be kept quiet. [mark] is the
/// mark as the year has it; [onMark] asks for another and answers once it is
/// saved or taken back. [onGo] leaves for the original itself; without it
/// there is nowhere to go. [onFilter] narrows the tunnel to one of [about],
/// and [onPlan] plans the next time with the person the card is of. [onDay]
/// shows all of its day, and [postActions] are what a post can become. The week stretches behind the card.
Future<void> showTunnelOpenedCard(
  BuildContext context, {
  required TunnelPlacedMoment placed,
  required ValueListenable<TunnelMark> mark,
  required String kindLine,
  required Future<bool> Function(TunnelMark mark) onMark,
  required VoidCallback? onGo,
  ProviderListenable<String?>? photo,
  Future<bool> Function(AudioHighlight highlight)? onHighlight,
  List<TunnelAbout> about = const [],
  ValueChanged<TunnelFilter>? onFilter,
  VoidCallback? onPlan,
  VoidCallback? onDay,
  List<TunnelPostAction> postActions = const [],
}) {
  final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: TunnelSceneHues.space.withValues(alpha: 0.74),
    transitionDuration: reduceMotion
        ? MotionDurations.short3
        : MotionDurations.medium4,
    pageBuilder: (context, _, _) => Theme(
      // Part of the scene, so dark whatever the app theme.
      data: DesignSystemTheme.dark(),
      child: TunnelOpenedCard(
        placed: placed,
        photo: photo,
        mark: mark,
        kindLine: kindLine,
        onMark: onMark,
        onGo: onGo,
        onHighlight: onHighlight,
        about: about,
        onFilter: onFilter,
        onPlan: onPlan,
        onDay: onDay,
        postActions: postActions,
      ),
    ),
    transitionBuilder: (context, animation, _, child) {
      if (reduceMotion) return FadeTransition(opacity: animation, child: child);
      final t = MotionCurves.emphasizedDecelerate.transform(animation.value);
      return Opacity(
        opacity: t.clamp(0.0, 1.0),
        child: Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 1 / 700)
            ..rotateY((1 - t) * -0.4 * math.pi)
            ..multiply(
              Matrix4.diagonal3Values(0.6 + 0.4 * t, 0.6 + 0.4 * t, 1),
            ),
          child: child,
        ),
      );
    },
  );
}

class TunnelOpenedCard extends ConsumerStatefulWidget {
  const new({
    required this.placed,
    required this.mark,
    required this.kindLine,
    required this.onMark,
    required this.onGo,
    this.photo,
    this.onHighlight,
    this.about = const [],
    this.onFilter,
    this.onPlan,
    this.onDay,
    this.postActions = const [],
    super.key,
  });

  final TunnelPlacedMoment placed;

  /// Its photo as the year has it now: one can arrive while the card is open.
  final ProviderListenable<String?>? photo;

  /// Changes at once on a request, and back when a save fails, also one from
  /// before this card was opened.
  final ValueListenable<TunnelMark> mark;

  /// The current the moment hangs on and its date, or the kind and length
  /// of a finished project.
  final String kindLine;
  final Future<bool> Function(TunnelMark mark) onMark;
  final VoidCallback? onGo;

  /// Check-ins only: saves another best moment of the recording.
  final Future<bool> Function(AudioHighlight highlight)? onHighlight;

  /// Who and what the tunnel can be narrowed to from here.
  final List<TunnelAbout> about;
  final ValueChanged<TunnelFilter>? onFilter;

  /// People only: plans the next time with them.
  final VoidCallback? onPlan;

  /// Shows all of the day it is of.
  final VoidCallback? onDay;

  /// What a post can become, the likeliest first.
  final List<TunnelPostAction> postActions;

  @override
  ConsumerState<TunnelOpenedCard> createState() => _TunnelOpenedCardState();
}

class _TunnelOpenedCardState extends ConsumerState<TunnelOpenedCard> {
  /// The widest the opened card gets, in logical pixels.
  static const double _maxWidth = 340;

  /// True while a mark is being saved: one change at a time.
  bool _saving = false;

  Future<void> _toggle(TunnelMark mark) async {
    if (_saving) return;
    _saving = true;
    await widget.onMark(widget.mark.value == mark ? TunnelMark.none : mark);
    _saving = false;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final moment = widget.placed.moment;
    final styles = tokens.typography.styles;
    final radius = Radius.circular(tokens.radii.m);
    final arrived = switch (widget.photo) {
      null => null,
      final photo => ref.watch(photo),
    };
    final photo = arrived ?? moment.photoPath;
    final body = moment.body ?? (moment.cue.isEmpty ? null : moment.cue);
    return SafeArea(
      minimum: EdgeInsets.all(tokens.spacing.step6),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxWidth),
          child: Semantics(
            scopesRoute: true,
            namesRoute: true,
            explicitChildNodes: true,
            label: moment.title,
            child: Material(
              color: tokens.colors.background.level01,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.all(radius),
                side: BorderSide(
                  color: widget.placed.color.withValues(alpha: 0.55),
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (photo != null)
                    Flexible(
                      child: AspectRatio(
                        aspectRatio: 16 / 10,
                        child: TunnelPhoto(path: photo),
                      ),
                    ),
                  Flexible(
                    // Keeps its place in the text when a photo arrives above.
                    key: const ValueKey('body'),
                    flex: photo == null ? 1 : 2,
                    // All of it scrolls, so a short screen or large text
                    // cuts nothing off.
                    child: SingleChildScrollView(
                      padding: EdgeInsets.all(tokens.spacing.cardPadding),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.kindLine,
                            style: styles.others.caption.copyWith(
                              color: tokens.colors.text.mediumEmphasis,
                            ),
                          ),
                          SizedBox(height: tokens.spacing.step2),
                          if (moment.checkIn case final checkIn?
                              when checkIn.kind ==
                                  TunnelCheckInKind.report) ...[
                            Text(
                              checkIn.summary ?? checkIn.name,
                              style: styles.heading.heading3.copyWith(
                                color: tokens.colors.text.highEmphasis,
                              ),
                            ),
                            SizedBox(height: tokens.spacing.step4),
                            AgentMarkdownView(
                              checkIn.ownWords ?? '',
                              style: styles.body.bodyMedium.copyWith(
                                color: tokens.colors.text.highEmphasis,
                              ),
                            ),
                          ] else if (moment.checkIn != null)
                            TunnelCheckInWords(
                              moment: moment,
                              onHighlight:
                                  widget.onHighlight ?? (_) async => false,
                            )
                          else
                            Text(
                              moment.title,
                              style: styles.heading.heading3.copyWith(
                                color: tokens.colors.text.highEmphasis,
                              ),
                            ),
                          if (moment.report case final report?)
                            _TunnelReport(
                              report: report,
                              eventTitle: moment.title,
                            ),
                          if (body != null) ...[
                            SizedBox(height: tokens.spacing.step4),
                            // Beside the owner's own account, and without one,
                            // it is clear whose this is.
                            if (moment.isBodyByAgent)
                              Text(
                                context.messages.taskDocumentsWrittenByAgent,
                                style: styles.others.caption.copyWith(
                                  color: tokens.colors.text.mediumEmphasis,
                                ),
                              ),
                            Text(
                              body,
                              maxLines: moment.report == null
                                  ? null
                                  : _foldedLines,
                              overflow: moment.report == null
                                  ? null
                                  : TextOverflow.ellipsis,
                              style: styles.body.bodyMedium.copyWith(
                                color: tokens.colors.text.highEmphasis,
                              ),
                            ),
                          ],
                          if (widget.onFilter case final onFilter?
                              when widget.about.isNotEmpty) ...[
                            SizedBox(
                              height: isDesktop
                                  ? tokens.spacing.step5
                                  : tokens.spacing.step4,
                            ),
                            Wrap(
                              spacing: tokens.spacing.step3,
                              // On touch the targets already keep the rows apart.
                              runSpacing: isDesktop ? tokens.spacing.step3 : 0,
                              children: [
                                for (final (:filter, :name, :color)
                                    in widget.about)
                                  DesignSystemChip(
                                    label: filter.kind == TunnelFilterKind.event
                                        ? context.messages.timeTunnelEventAround
                                        : name,
                                    semanticsLabel:
                                        filter.kind == TunnelFilterKind.event
                                        ? context.messages.timeTunnelAround(
                                            name,
                                          )
                                        : '$name, ${context.messages.timeTunnelShowIn}',
                                    avatar: Icon(
                                      tunnelFilterIcon(filter.kind),
                                      size: IconSizes.xs,
                                      color: color,
                                    ),
                                    size: isDesktop
                                        ? DesignSystemChipSize.compactPill
                                        : DesignSystemChipSize.pillTouch,
                                    onPressed: () => onFilter(filter),
                                  ),
                              ],
                            ),
                          ],
                          if (widget.onDay case final onDay?) ...[
                            SizedBox(height: tokens.spacing.step3),
                            DesignSystemButton(
                              key: const ValueKey('timeTunnelAllOfDay'),
                              label: context.messages.timeTunnelAllOfDay,
                              variant: DesignSystemButtonVariant.tertiary,
                              leadingIcon: LottiIcons.calendar,
                              tapTargetSize: MaterialTapTargetSize.padded,
                              onPressed: onDay,
                            ),
                          ],
                          SizedBox(height: tokens.spacing.step5),
                          // One row: the way to the original first.
                          SizedBox(
                            width: double.infinity,
                            child: Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: tokens.spacing.step3,
                              runSpacing: tokens.spacing.step3,
                              children: [
                                if (widget.onPlan case final onPlan?)
                                  DesignSystemButton(
                                    label: context.messages
                                        .relationshipPlanMeeting(moment.title),
                                    onPressed: onPlan,
                                  ),
                                for (final (index, (:label, :onTap))
                                    in widget.postActions.indexed)
                                  DesignSystemButton(
                                    label: label,
                                    leadingIcon: index == 0
                                        ? LottiIcons.addEvent
                                        : null,
                                    variant: index == 0
                                        ? DesignSystemButtonVariant.primary
                                        : DesignSystemButtonVariant.outlined,
                                    onPressed: onTap,
                                  ),
                                if (widget.onGo case final onGo?)
                                  DesignSystemButton(
                                    label: _goLabel(context, moment),
                                    // One step leads on; the page is the
                                    // quieter way.
                                    variant:
                                        widget.onPlan == null &&
                                            widget.postActions.isEmpty
                                        ? DesignSystemButtonVariant.primary
                                        : DesignSystemButtonVariant.outlined,
                                    onPressed: onGo,
                                  ),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (moment.canMark) ...[
                                      _markButton(
                                        TunnelMark.mattered,
                                        context.messages.timeTunnelMattered,
                                        icon: LottiIcons.star,
                                        chosen: LottiIconsFilled.star,
                                      ),
                                      _markButton(
                                        TunnelMark.quiet,
                                        context.messages.timeTunnelKeepQuiet,
                                        icon: LottiIcons.hidden,
                                        chosen: LottiIcons.hidden,
                                      ),
                                    ],
                                    IconButton(
                                      icon: const Icon(LottiIcons.close),
                                      color: tokens.colors.text.mediumEmphasis,
                                      tooltip: MaterialLocalizations.of(
                                        context,
                                      ).closeButtonTooltip,
                                      onPressed: () =>
                                          Navigator.of(context).pop(),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _goLabel(BuildContext context, TunnelMoment moment) {
    final messages = context.messages;
    return switch (moment.checkIn?.kind) {
      null when moment.isPerson => messages.timeTunnelOpenPerson,
      null when moment.isSummary => messages.timeTunnelOpenProject,
      null => messages.timeTunnelOpenEvent,
      TunnelCheckInKind.day => messages.timeTunnelOpenDay,
      TunnelCheckInKind.goal ||
      TunnelCheckInKind.person => messages.timeTunnelOpenCheckIn,
      TunnelCheckInKind.report => messages.timeTunnelOpenReport,
      _ => messages.queryOpenEntry,
    };
  }

  Widget _markButton(
    TunnelMark mark,
    String label, {
    required IconData icon,
    required IconData chosen,
  }) => ValueListenableBuilder(
    valueListenable: widget.mark,
    builder: (context, current, _) {
      final colors = context.designTokens.colors;
      final isChosen = current == mark;
      return Semantics(
        toggled: isChosen,
        child: IconButton(
          key: ValueKey('timeTunnelMark_${mark.name}'),
          icon: Icon(isChosen ? chosen : icon),
          color: isChosen
              ? colors.interactive.enabled
              : colors.text.mediumEmphasis,
          tooltip: label,
          onPressed: () => _toggle(mark),
        ),
      );
    },
  );
}

/// How much shows of the agent's account below the report. The rest is on the
/// event's page.
const int _foldedLines = 2;

/// The report on the event: when the owner closed it, and its text.
class _TunnelReport extends StatelessWidget {
  const new({required this.report, required this.eventTitle});

  final TunnelReport report;
  final String eventTitle;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final styles = tokens.typography.styles;
    final data = report.document.data;
    final title = report.title;
    return Padding(
      padding: EdgeInsets.only(top: tokens.spacing.step4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: tokens.spacing.step1,
        children: [
          Row(
            spacing: tokens.spacing.step2,
            children: [
              Icon(
                LottiIcons.verified,
                size: IconSizes.xs,
                color: tokens.colors.interactive.enabled,
              ),
              Expanded(
                child: Text(
                  // The date of the text below it, also where that was changed since.
                  [
                    context.messages.timeTunnelReport,
                    context.messages.eventReportClosedOn(
                      DateFormat.yMMMd(
                        context.messages.localeName,
                      ).format(data.closing!.closedAt.toLocal()),
                    ),
                  ].join(' · '),
                  style: styles.others.caption.copyWith(
                    color: tokens.colors.text.mediumEmphasis,
                  ),
                ),
              ),
            ],
          ),
          if (title.isNotEmpty && title != eventTitle.trim())
            Text(
              title,
              style: styles.subtitle.subtitle1.copyWith(
                color: tokens.colors.text.highEmphasis,
              ),
            ),
          AgentMarkdownView(
            report.text,
            style: styles.body.bodyMedium.copyWith(
              color: tokens.colors.text.highEmphasis,
            ),
          ),
        ],
      ),
    );
  }
}
