import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Whether the Agenda shows only what is left: its open plan items, events,
/// due tasks and goals. Time spent is not something left, so it stays.
///
/// Held here rather than in the page's `State`, which every date change
/// discards. In memory only: a fresh app start shows everything.
final NotifierProvider<DayAgendaLeftOnly, bool> dayAgendaLeftOnlyProvider =
    NotifierProvider<DayAgendaLeftOnly, bool>(
      DayAgendaLeftOnly.new,
      name: 'dayAgendaLeftOnlyProvider',
    );

/// Holds [dayAgendaLeftOnlyProvider].
class DayAgendaLeftOnly extends Notifier<bool> {
  @override
  bool build() => false;

  /// Whether only what is left is shown.
  bool get leftOnly => state;
  set leftOnly(bool value) => state = value;
}
