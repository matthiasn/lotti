import 'package:intl/intl.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:lotti/logic/apple_moments.dart';

/// What a picked moment says that an event has no field for, a line each, to
/// start its note from. [others] are the contacts who are not among the people in
/// Lotti.
String momentNotes(
  AppLocalizations messages,
  AppleMoment moment, {
  required List<String> others,
}) => [
  if (others.isNotEmpty) messages.momentNoteWith(others.join(', ')),
  for (final workout in moment.workouts) _workout(messages, workout),
  if (moment.steps > 0) messages.momentNoteSteps(moment.steps),
  ...moment.heard,
  if (moment.mood case final mood?) messages.momentNoteMood(mood.name),
].join('\n');

String _workout(AppLocalizations messages, MomentWorkout workout) {
  final (:name, :metres, :duration) = workout;
  return [
    name ?? messages.momentNoteWorkout,
    if (metres != null && metres >= 100)
      '${NumberFormat('0.#', messages.localeName).format(metres / 1000)} km',
    if (duration != null && duration.inMinutes > 0) '${duration.inMinutes} min',
  ].join(', ');
}
