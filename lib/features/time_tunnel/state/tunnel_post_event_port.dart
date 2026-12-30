import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';

/// Makes an event of the post [postId]. Answers its id once it is saved, or null.
typedef TunnelEventMaker = Future<String?> Function(
  BuildContext context,
  String postId,
);

/// Adds the post [postId] to [event], and answers whether that worked.
/// [onTakenBack] is called when the user undoes it.
typedef TunnelPostAdder = Future<bool> Function(
  BuildContext context,
  String postId,
  TunnelHost event, {
  required VoidCallback onTakenBack,
});

/// What an imported post can become. Null until the composition root wires the
/// events feature, and while that is off.
final Provider<({TunnelEventMaker make, TunnelPostAdder add})?>
tunnelPostEventsProvider =
    Provider<({TunnelEventMaker make, TunnelPostAdder add})?>(
      (ref) => null,
      name: 'tunnelPostEventsProvider',
    );
