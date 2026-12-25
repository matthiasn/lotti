import 'dart:math' as math;

import 'package:lotti/classes/tunnel_view.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_scene.dart';

/// How many weeks back [view] starts in [scene], or null when that has not been
/// read.
double? tunnelStartOf(TunnelScene scene, TunnelView view) {
  final filter = view.filter;
  final year = scene.year;
  final moments = scene.moments;
  if (filter?.kind == TunnelFilterKind.event) {
    return moments.where((it) => it.moment.id == filter!.id).firstOrNull?.tau;
  } else if (filter?.asMonth case final month?) {
    final end = year.weeksBack(DateTime(month.year, month.month + 1, 0, 12));
    return end < year.weeks.length ? end : null;
  } else if (filter == null || filter.kind == TunnelFilterKind.person) {
    return 0;
  } else {
    final weeks = [
      // One that shows a card, where there is any.
      if (moments.where((it) => !it.moment.staysLight).firstOrNull ??
              moments.firstOrNull
          case final newest?)
        newest.tau,
      for (final current in year.currents)
        if (current.id == filter.id)
          if (current.weekSeconds.indexWhere((it) => it > 0) case final week
              when week >= 0)
            week.toDouble(),
    ];
    return weeks.isEmpty ? null : weeks.reduce(math.min);
  }
}
