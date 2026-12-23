import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/journal_entities.dart';

/// Turns a voice note nothing holds into a task that holds it, and returns
/// the task, or null when it could not be made.
typedef VoiceNoteTaskMaker = Future<Task?> Function(JournalAudio note);

/// The bell's way to make a task from a voice note.
///
/// A seam: task creation lives in features ranked above this one, so the
/// composition root binds it (`appFeatureWiringOverrides`). Null where
/// nothing is bound, and the bell then offers no "Make it a task".
final voiceNoteTaskMakerProvider = Provider<VoiceNoteTaskMaker?>(
  (ref) => null,
  name: 'voiceNoteTaskMakerProvider',
);

/// The voice notes a task is being made from right now, by id.
///
/// Shared by every bell: each page has its own, and a note stays listed
/// until its link lands, so a second tap on another page's bell must not
/// make a second task. A plain set: nothing draws from it.
final voiceNoteTasksInFlightProvider = Provider<Set<String>>(
  (ref) => <String>{},
  name: 'voiceNoteTasksInFlightProvider',
);
