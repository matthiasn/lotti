import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lotti/classes/tunnel_view.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_moments.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_check_in.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_plan_port.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_year_controller.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_opened_card.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_post_actions.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/providers/audio_player_controller.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/nav_service.dart';

/// When [moment] was: its date, or how long the trip or project ran. A
/// check-in says first what it is about.
String tunnelWhenLine(BuildContext context, TunnelMoment moment) {
  if (moment.isPerson) return context.messages.timeTunnelTogetherToday;
  final span = moment.span;
  if (!moment.isSummary || span == null) {
    final day = DateFormat.MMMd(
      Localizations.localeOf(context).toString(),
    ).format(moment.at);
    final checkIn = moment.checkIn;
    return checkIn == null ? day : '${_aboutLine(context, checkIn)} · $day';
  }
  final messages = context.messages;
  final trip = moment.summaryKind == TunnelCurrentKind.trip;
  final days = span.inDays < 1 ? 1 : span.inDays;
  if (days < 14) {
    return trip
        ? messages.timeTunnelSummaryTripDays(days)
        : messages.timeTunnelSummaryProjectDays(days);
  }
  final weeks = (days / 7).round();
  return trip
      ? messages.timeTunnelSummaryTripWeeks(weeks)
      : messages.timeTunnelSummaryProjectWeeks(weeks);
}

/// [month] with its year, as a heading.
String tunnelMonthName(BuildContext context, DateTime month) =>
    toBeginningOfSentenceCase(
      DateFormat(
        'LLLL y',
        Localizations.localeOf(context).toString(),
      ).format(month),
    );

/// How far back [tau] weeks are, in words.
String tunnelDistance(BuildContext context, double tau) =>
    switch (tau.round()) {
      < 1 => context.messages.timeTunnelThisWeek,
      final weeks when weeks < 2 * tunnelWeekCount =>
        context.messages.timeTunnelWeeksBack(weeks),
      final weeks => context.messages.timeTunnelYearsBack(
        weeks ~/ tunnelWeekCount,
      ),
    };

/// What a check-in is about: the goal, the person, or the day. For a post its
/// platform, and around an event what it is.
String _aboutLine(BuildContext context, TunnelCheckIn checkIn) =>
    switch (checkIn.kind) {
      TunnelCheckInKind.goal ||
      TunnelCheckInKind.person ||
      TunnelCheckInKind.post ||
      TunnelCheckInKind.joined => checkIn.name,
      TunnelCheckInKind.day => context.messages.timeTunnelYourDay,
      TunnelCheckInKind.report => context.messages.timeTunnelReport,
      TunnelCheckInKind.recording => context.messages.eventsVoiceNote,
      TunnelCheckInKind.note => context.messages.eventsTimelineNote,
      TunnelCheckInKind.photo => context.messages.eventsTimelinePhoto,
    };

/// What a screen reader says for [moment].
String tunnelMomentLabel(BuildContext context, TunnelMoment moment) =>
    '${moment.title}, ${tunnelWhenLine(context, moment)}';

/// Tells a screen reader that travel came to [moment].
Future<void> announceTunnelMoment(BuildContext context, TunnelMoment moment) =>
    SemanticsService.sendAnnouncement(
      View.of(context),
      tunnelMomentLabel(context, moment),
      Directionality.of(context),
    );

/// The page of the original of [moment].
String tunnelOriginalPath(TunnelMoment moment) {
  final root = moment.isPerson
      ? 'people'
      : moment.isSummary
      ? 'projects'
      : 'events';
  return moment.checkIn?.path ?? '/$root/${moment.id}';
}

/// The way to the page at a path, or null while its tab is off.
typedef TunnelGoTo = VoidCallback? Function(String path);

/// Opens the card of [placed], which shows [mark] and can change it. [goTo]
/// leads to the original; without one, over the whole window, it closes first.
/// [onFilter] narrows the year to someone or something the memory is about,
/// other than what it is narrowed to by [filter] already. [onDay] shows all of
/// its day. [onEvent] is told of the event a post became or went into.
void openTunnelMoment(
  BuildContext context,
  WidgetRef ref,
  TunnelPlacedMoment placed,
  ValueListenable<TunnelMark> mark, {
  TunnelGoTo? goTo,
  TunnelFilter? filter,
  ValueChanged<TunnelFilter>? onFilter,
  VoidCallback? onDay,
  ValueChanged<String>? onEvent,
}) {
  final moment = placed.moment;
  final when = moment.isSummary
      ? tunnelWhenLine(context, moment)
      : DateFormat.yMMMMd(
          Localizations.localeOf(context).toString(),
        ).format(moment.at);
  final current = placed.current;
  final checkIn = moment.checkIn;
  final path = tunnelOriginalPath(moment);
  final planner = moment.isPerson ? ref.read(tunnelPlannerProvider) : null;
  final closed = showTunnelOpenedCard(
    context,
    placed: placed,
    photo: tunnelYearControllerProvider.select(
      (year) => year.value?.moments
          .firstWhereOrNull((it) => it.id == moment.id)
          ?.photoPath,
    ),
    mark: mark,
    kindLine: checkIn != null
        ? '${_aboutLine(context, checkIn)} · $when'
        // Its names are on the card where they lead somewhere.
        : current == null || moment.isSummary || onFilter != null
        ? when
        : '${current.name} · $when',
    onHighlight: checkIn?.recording == null
        ? null
        : (highlight) => ref
              .read(tunnelYearControllerProvider.notifier)
              .setHighlight(moment.id, highlight),
    onMark: (mark) => ref
        .read(tunnelYearControllerProvider.notifier)
        .setMark(moment.id, mark),
    about: [
      for (final it in moment.about)
        if (it.filter != filter) it,
    ],
    onFilter: onFilter == null
        ? null
        : (filter) {
            Navigator.of(context, rootNavigator: true).pop();
            onFilter(filter);
          },
    onDay: onDay == null
        ? null
        : () {
            Navigator.of(context, rootNavigator: true).pop();
            onDay();
          },
    onPlan: planner == null
        ? null
        : () {
            Navigator.of(context, rootNavigator: true).pop();
            planner(context, moment.id).ignore();
          },
    postActions: [
      for (final (:label, :onTap) in tunnelPostActions(
        context,
        ref,
        moment,
        onDone: onEvent,
      ))
        (
          label: label,
          onTap: () {
            Navigator.of(context, rootNavigator: true).pop();
            onTap();
          },
        ),
    ],
    onGo: switch ((goTo ?? tunnelGoTo(context, ref))(path)) {
      null => null,
      final go => () {
        Navigator.of(context, rootNavigator: true).pop();
        go();
      },
    },
  );
  if (checkIn?.recording case final recording?) {
    // The tunnel has no player to stop a recording with, so it ends with the
    // card it was started from.
    final providers = ProviderScope.containerOf(context, listen: false);
    closed
        .whenComplete(
          () => providers
              .read(audioPlayerControllerProvider.notifier)
              .pauseAudioNote(recording.meta.id),
        )
        .ignore();
  }
}

/// The ways out of a year that covers the whole window, so it closes first.
TunnelGoTo tunnelGoTo(BuildContext context, WidgetRef ref) =>
    (path) => ref.read(navServiceProvider).canBeamTo(path)
    ? () {
        Navigator.of(context, rootNavigator: true).pop();
        beamToNamed(path);
      }
    : null;
