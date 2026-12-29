import 'package:latlong2/latlong.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_check_in.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_sources.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';

/// How long before and after an event a post from the same place belongs to it,
/// and one that does not say where it is from.
const _sameTrip = Duration(days: 3);
const _sameDays = Duration(days: 1);

/// As far as one goes in a day on a trip, in metres.
const _sameArea = 50000.0;

/// The event [post] can be added to, the nearest in time: one of [events] that was
/// made of posts itself, around the same days and not from somewhere else. Null
/// when there is none, and for all that is not a post.
///
/// Posts seldom come alone: the second one of a trip is not another event.
TunnelHost? tunnelEventForPost(
  TunnelCheckInSource post,
  Iterable<TunnelEventSource> events,
) {
  if (post.checkIn.kind != TunnelCheckInKind.post) return null;
  TunnelEventSource? nearest;
  var least = _sameTrip;
  for (final event in events) {
    final places = event.postPlaces;
    if (places == null) continue;
    final until = event.until ?? event.at;
    final apart = post.at.isBefore(event.at)
        ? event.at.difference(post.at)
        : post.at.isAfter(until)
        ? post.at.difference(until)
        : Duration.zero;
    final here = post.place;
    final isKnown = here != null && places.isNotEmpty;
    if (apart > (isKnown ? _sameTrip : _sameDays)) continue;
    if (nearest != null && apart >= least) continue;
    if (isKnown &&
        !places.any(
          (there) =>
              const Distance()(
                LatLng(here.latitude, here.longitude),
                LatLng(there.latitude, there.longitude),
              ) <=
              _sameArea,
        )) {
      continue;
    }
    nearest = event;
    least = apart;
  }
  return nearest == null ? null : (id: nearest.id, title: nearest.title);
}
