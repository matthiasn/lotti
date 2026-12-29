import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_post_event_port.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_year_controller.dart';
import 'package:lotti/l10n/app_localizations_context.dart';

/// Something to do with a post from its card.
typedef TunnelPostAction = ({String label, VoidCallback onTap});

/// What the post [moment] can become, the likeliest first: part of an event that
/// is there already, or an event of its own. The years show it once it is done,
/// and [onDone] is told the event. Empty for all that is not a post, and
/// while events are off.
List<TunnelPostAction> tunnelPostActions(
  BuildContext context,
  WidgetRef ref,
  TunnelMoment moment, {
  ValueChanged<String>? onDone,
}) {
  final events = ref.read(tunnelPostEventsProvider);
  if (events == null || !moment.canBecomeEvent) return const [];
  final years = ref.read(tunnelYearControllerProvider.notifier);

  Future<void> show(String? eventId) async {
    if (eventId == null || !context.mounted) return;
    await years.readAgain(moment.at);
    if (context.mounted) onDone?.call(eventId);
  }

  return [
    if (moment.fitsInto case final event?)
      (
        label: context.messages.timeTunnelAddToEvent(event.title),
        onTap: () => events
            .add(
              context,
              moment.id,
              event,
              onTakenBack: () {
                if (context.mounted) years.readAgain(moment.at).ignore();
              },
            )
            .then((isAdded) => show(isAdded ? event.id : null))
            .ignore(),
      ),
    (
      label: context.messages.timeTunnelMakeEvent,
      onTap: () => events.make(context, moment.id).then(show).ignore(),
    ),
  ];
}
