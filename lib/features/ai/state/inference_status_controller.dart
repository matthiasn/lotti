import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/classes/ai_response_type.dart';
import 'package:lotti/utils/cache_extension.dart';

/// Coarse lifecycle state of an inference run, surfaced to the UI.
enum InferenceStatus {
  idle,
  running,
  error,
}

/// Holds the [InferenceStatus] for a single (id, responseType) pair.
///
/// Defaults to [InferenceStatus.idle] and is briefly kept alive after disposal
/// ([inferenceStateCacheDuration]) so a status set just before teardown isn't
/// lost. Runs report through [InferenceStatusController.begin] and
/// [InferenceStatusController.end], which count them: a task's two recordings
/// transcribing at once share the task's key, and the first to finish must not
/// turn off the other's progress.
final NotifierProviderFamily<
  InferenceStatusController,
  InferenceStatus,
  ({AiResponseType aiResponseType, String id})
>
inferenceStatusControllerProvider = NotifierProvider.autoDispose
    .family<
      InferenceStatusController,
      InferenceStatus,
      ({String id, AiResponseType aiResponseType})
    >(
      InferenceStatusController.new,
      name: 'inferenceStatusControllerProvider',
    );

class InferenceStatusController extends Notifier<InferenceStatus> {
  new([
    ({String id, AiResponseType aiResponseType}) _ = (
      id: '',
      aiResponseType: AiResponseType.imageAnalysis,
    ),
  ]);

  @override
  InferenceStatus build() {
    ref.cacheFor(inferenceStateCacheDuration);
    return InferenceStatus.idle;
  }

  /// Runs started through [begin] that have not reached [end].
  var _inFlight = 0;

  /// Holds this status alive while a run is in flight: a long run outlasts
  /// [inferenceStateCacheDuration], and an unwatched status dropped then
  /// would read idle for a recording that is still transcribing.
  KeepAliveLink? _hold;

  // ignore: use_setters_to_change_properties
  void setStatus(InferenceStatus status) {
    state = status;
  }

  /// Marks one more run in flight: the status is running until every run
  /// begun here has ended.
  void begin() {
    _inFlight++;
    _hold ??= ref.keepAlive();
    state = InferenceStatus.running;
  }

  /// Ends one run with [outcome]. While another run is still in flight the
  /// status stays running; the last run to end sets its outcome.
  void end(InferenceStatus outcome) {
    if (_inFlight > 0) _inFlight--;
    if (_inFlight > 0) return;
    _hold?.close();
    _hold = null;
    state = outcome;
  }
}

/// True when ANY of responseTypes is currently running for id.
///
/// Aggregates the per-type [InferenceStatusController]s so a widget can show a
/// single "AI is working" indicator without subscribing to each type itself.
final NotifierProviderFamily<
  InferenceRunningController,
  bool,
  ({String id, Set<AiResponseType> responseTypes})
>
inferenceRunningControllerProvider = NotifierProvider.autoDispose
    .family<
      InferenceRunningController,
      bool,
      ({String id, Set<AiResponseType> responseTypes})
    >(
      InferenceRunningController.new,
      name: 'inferenceRunningControllerProvider',
    );

class InferenceRunningController extends Notifier<bool> {
  new(this._providerArgs);

  final ({String id, Set<AiResponseType> responseTypes}) _providerArgs;
  String get id => _providerArgs.id;
  Set<AiResponseType> get responseTypes => _providerArgs.responseTypes;

  @override
  bool build() {
    final runningStatuses = responseTypes.map((responseType) {
      final inferenceStatus = ref.watch(
        inferenceStatusControllerProvider((
          id: id,
          aiResponseType: responseType,
        )),
      );

      return inferenceStatus == InferenceStatus.running;
    });

    return runningStatuses.contains(true);
  }
}
