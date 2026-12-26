import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/classes/tunnel_view.dart';
import 'package:lotti/features/speech/state/recorder_controller.dart';
import 'package:lotti/features/speech/state/recorder_state.dart';
import 'package:lotti/features/speech/state/recording_homes.dart';
import 'package:lotti/features/speech/state/recording_origin.dart';
import 'package:lotti/features/speech/state/recording_return.dart';
import 'package:lotti/features/speech/state/recording_start_guard.dart';
import 'package:lotti/features/speech/state/recording_subject.dart';
import 'package:lotti/providers/service_providers.dart';

/// The origin of a take starting now, through [read] (a `Ref`'s or a
/// `WidgetRef`'s): the route on screen, and the scroll offset its page
/// reported, if it reports one.
///
/// Null where the app's navigation is not wired up — a recorder mounted on
/// its own, in a widgetbook story or on a test bench. Such a take has no
/// way back, which the strip shows as a subject with no arrow.
RecordingOrigin? captureRecordingOrigin(
  T Function<T>(ProviderListenable<T> provider) read, {
  String? subjectId,
}) {
  final String route;
  try {
    route = read(navServiceProvider).activeRoute;
  } on ProviderException {
    return null;
  }
  return RecordingOrigin(
    route: route,
    subjectId: subjectId,
    scrollOffset: read(recordingOriginScrollProvider).offsetFor(route),
  );
}

/// Whether a take shown on the recording strip is being stopped and saved —
/// from the Stop tap until it is saved, or could not be. The strip
/// holds its place through it, so a second tap lands on nothing. A take drawn
/// in its home's action bar or a check-in never sets it: there is no strip
/// to hold, and holding one would push the page up for the save.
final recordingSavingProvider = NotifierProvider<RecordingSaving, bool>(
  RecordingSaving.new,
  name: 'recordingSavingProvider',
);

class RecordingSaving extends Notifier<bool> {
  @override
  bool build() => false;

  /// Whether a take is being saved now.
  bool get saving => state;
  set saving(bool saving) => state = saving;
}

/// Why the last microphone press, or the last Stop, left no recording: null
/// until one did. The shell says so (`showRecordingFailure`), wherever the
/// user is.
final recordingFailureProvider =
    NotifierProvider<RecordingFailureNotifier, InlineRecordingFailure?>(
      RecordingFailureNotifier.new,
      name: 'recordingFailureProvider',
    );

class RecordingFailureNotifier extends Notifier<InlineRecordingFailure?> {
  @override
  InlineRecordingFailure? build() => null;

  // A microphone refused twice is said twice.
  @override
  bool updateShouldNotify(
    InlineRecordingFailure? previous,
    InlineRecordingFailure? next,
  ) => true;

  /// Says that a take failed to start, or to be saved, for [failure].
  // ignore: use_setters_to_change_properties
  void report(InlineRecordingFailure failure) => state = failure;
}

final recordingSessionProvider = Provider<RecordingSession>((ref) {
  final session = RecordingSession(ref);
  ref.onDispose(session.dispose);
  return session;
}, name: 'recordingSessionProvider');

/// The one way a microphone starts a take: on the recording strip, at once,
/// with no sheet in between.
///
/// [start] applies the rule every way of starting shares
/// ([decideRecordingStart]), captures where the take started
/// ([RecordingOrigin]) and starts the app-wide recorder. Its future
/// completes when the take is saved — with the audio entry's id — or with
/// `null` when it is discarded or never started. [stop] saves the take and
/// starts its automatic prompts; [discard] throws it away; and
/// [returnToOrigin] takes the user back to where it started.
class RecordingSession {
  new(this._ref);

  final Ref _ref;

  /// The take started here, answered when it is saved or dropped.
  Completer<String?>? _take;

  /// Hears how [_take] ends when another host ends it — a check-in composer
  /// that attached to it and stopped it, say — so its caller is answered
  /// either way.
  StreamSubscription<String?>? _takeEnded;

  /// True while [start] waits on the recorder, so a second press in that
  /// moment attaches to the take on its way instead of replacing it.
  bool _starting = false;

  /// True while [stop] saves, so a second Stop — a double tap — cannot stop
  /// again and report a saved take as not saved.
  bool _stopping = false;

  AudioRecorderController get _recorder =>
      _ref.read(audioRecorderControllerProvider.notifier);

  void _report(InlineRecordingFailure failure) =>
      _ref.read(recordingFailureProvider.notifier).report(failure);

  /// Starts a take linked to [linkedId] and filed under [categoryId].
  ///
  /// - A take already running for [linkedId] is not started again, and
  ///   nothing opens over it: it already shows in its bar, on the strip or
  ///   in the sidebar. The future is that take's own, when it was started
  ///   here.
  /// - A take running for anything else is left alone: the user is asked
  ///   whether to stop it, and the future is `null`.
  /// - A start the recorder refuses is reported
  ///   ([recordingFailureProvider]).
  ///
  /// [origin] defaults to the route on screen, with the scroll offset its
  /// page reported. [transcriptionHandledByCaller] keeps the recorder's own
  /// automation off this take; the caller transcribes it once it hears the
  /// id. Nothing navigates on its own when a take is saved.
  Future<String?> start({
    String? linkedId,
    String? categoryId,
    bool transcriptionHandledByCaller = false,
    RecordingOrigin? origin,
  }) async {
    switch (decideRecordingStart(
      _ref.read(audioRecorderControllerProvider),
      linkedId: linkedId,
    )) {
      case RecordingStartDecision.busy:
        _report(InlineRecordingFailure.recorderBusy);
        return null;
      case RecordingStartDecision.attach:
        return _take?.future;
      case RecordingStartDecision.start:
        if (_starting) return _take?.future;
    }
    final take = Completer<String?>();
    _take = take;
    _starting = true;
    final AudioRecordingFailure? failure;
    try {
      await _takeEnded?.cancel();
      _takeEnded = _recorder.takeEnded.listen((entryId) {
        // The session's own stop and discard let go of the take first; one
        // still held here was ended by someone else.
        if (identical(_take, take)) {
          _take = null;
          _settle(take, entryId);
        }
      });
      _recorder.setCategoryId(categoryId);
      failure = await _recorder.record(
        linkedId: linkedId,
        transcriptionHandledByCaller: transcriptionHandledByCaller,
        origin:
            origin ?? captureRecordingOrigin(_ref.read, subjectId: linkedId),
      );
    } finally {
      _starting = false;
    }
    if (failure != null) {
      if (identical(_take, take)) _take = null;
      _settle(take, null);
      _report(failureOfStart(failure));
    }
    return take.future;
  }

  /// Stops and saves the running take, whose automatic prompts then start in
  /// the background. A take that could not be saved is reported
  /// ([recordingFailureProvider]).
  Future<void> stop() async {
    final running = _ref.read(audioRecorderControllerProvider);
    if (_stopping || !running.isTakeActive) return;
    _stopping = true;
    final saving = _ref.read(recordingSavingProvider.notifier)
      ..saving = takeAwayFromHome(_ref.read);
    try {
      await _stopRunning();
    } finally {
      _stopping = false;
      saving.saving = false;
    }
  }

  Future<void> _stopRunning() async {
    final take = _take;
    _take = null;
    final entryId = await _recorder.stop();
    if (take != null) _settle(take, entryId);
    if (entryId == null) _report(InlineRecordingFailure.notSaved);
  }

  /// Throws the running take away, after a ✕ was confirmed.
  Future<void> discard() async {
    final take = _take;
    _take = null;
    if (take != null) _settle(take, null);
    await _recorder.cancel();
  }

  /// Takes the user back to where [origin]'s take started; false when there
  /// is nowhere left to go.
  ///
  /// The origin route first, with its scroll offset owed to the page; else,
  /// when that route no longer resolves (its tab was switched off), the
  /// subject's own page by its kind. A subject deleted since leaves nowhere
  /// to go. Arriving at a subject highlights its live record button once.
  Future<bool> returnToOrigin(RecordingOrigin origin) async {
    final nav = _ref.read(navServiceProvider);
    final subjectId = origin.subjectId;
    final subject = subjectId == null
        ? null
        : await _ref.read(recordingSubjectProvider(subjectId).future);
    if (subjectId != null &&
        subject == null &&
        !isTunnelMonthNotesId(subjectId)) {
      return false;
    }
    final fallback = subject == null ? null : recordingSubjectRoute(subject);
    final String target;
    if (nav.canBeamTo(origin.route)) {
      target = origin.route;
      final offset = origin.scrollOffset;
      if (offset != null) {
        _ref.read(recordingOriginScrollProvider).requestRestore(target, offset);
      }
    } else if (fallback != null && nav.canBeamTo(fallback)) {
      target = fallback;
    } else {
      return false;
    }
    if (Uri.parse(target).pathSegments case ['tasks', final taskId]) {
      // Not a beam alone: it would leave a task linked from this one, opened
      // since, over it in the desktop pane.
      nav.openTask(taskId);
    } else {
      nav.beamToNamed(target);
    }
    if (subjectId != null) {
      _ref.read(recordingArrivalProvider.notifier).arrive(subjectId);
    }
    return true;
  }

  /// Stops listening for the take's end.
  void dispose() => _takeEnded?.cancel();

  void _settle(Completer<String?> take, String? entryId) {
    if (!take.isCompleted) take.complete(entryId);
  }
}
