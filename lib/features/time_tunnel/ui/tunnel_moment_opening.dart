import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_moments.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_year_controller.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_opened_card.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/nav_service.dart';

/// When [moment] was: its date, or how long the trip or project ran.
String tunnelWhenLine(BuildContext context, TunnelMoment moment) {
  final span = moment.span;
  if (!moment.isSummary || span == null) {
    return DateFormat.MMMd(
      Localizations.localeOf(context).toString(),
    ).format(moment.at);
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

/// Opens the card of [placed], which shows [mark] and can change it.
void openTunnelMoment(
  BuildContext context,
  WidgetRef ref,
  TunnelPlacedMoment placed,
  ValueListenable<TunnelMark> mark,
) {
  final moment = placed.moment;
  final when = moment.isSummary
      ? tunnelWhenLine(context, moment)
      : DateFormat.yMMMMd(
          Localizations.localeOf(context).toString(),
        ).format(moment.at);
  final current = placed.current;
  final path = '/${moment.isSummary ? 'projects' : 'events'}/${moment.id}';
  showTunnelOpenedCard(
    context,
    placed: placed,
    mark: mark,
    kindLine: current == null || moment.isSummary
        ? when
        : '${current.name} · $when',
    onMark: (mark) => ref
        .read(tunnelYearControllerProvider.notifier)
        .setMark(moment.id, mark),
    onGo: switch (tunnelGoTo(context, ref, path)) {
      null => null,
      final go => () {
        Navigator.of(context, rootNavigator: true).pop();
        go();
      },
    },
  );
}

/// The way to the page at [path], or null while its tab is off. The year
/// covers the whole window, so it closes first.
VoidCallback? tunnelGoTo(BuildContext context, WidgetRef ref, String path) =>
    ref.read(navServiceProvider).canBeamTo(path)
    ? () {
        Navigator.of(context, rootNavigator: true).pop();
        beamToNamed(path);
      }
    : null;
