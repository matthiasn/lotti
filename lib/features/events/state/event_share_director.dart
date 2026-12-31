import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart' show Rect;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/ai/constants/provider_config.dart';
import 'package:lotti/features/ai/repository/cloud_inference_repository.dart';
import 'package:lotti/features/ai/state/profile_automation_providers.dart';
import 'package:lotti/features/ai/util/ai_error_utils.dart';
import 'package:lotti/features/ai/util/speech_to_text_route.dart';
import 'package:lotti/features/events/logic/event_share.dart';
import 'package:lotti/features/events/logic/event_share_edit.dart';
import 'package:lotti/features/events/service/event_share_instructor.dart';
import 'package:lotti/features/events/state/event_share_controller.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/domain_logging.dart';

final eventShareInstructorProvider = Provider<EventShareInstructor>((ref) {
  final resolver = ref.watch(profileAutomationResolverProvider);
  return EventShareInstructor(
    repository: ref.watch(cloudInferenceRepositoryProvider),
    resolveProfile: resolver.resolveForSubject,
    categoryOf: resolver.categoryOfSubject,
  );
}, name: 'eventShareInstructorProvider');

/// Who gets what the user says about the summary of an event.
typedef EventShareListeners = ({
  /// Whether there is a model that can act on it.
  bool canAct,

  /// The names of the providers outside the user's devices it goes to.
  List<String> outside,
});

/// Known before the user says anything, and asked again each time the sheet
/// opens.
final FutureProviderFamily<EventShareListeners, String>
eventShareListenersProvider = FutureProvider.autoDispose
    .family<EventShareListeners, String>((ref, eventId) async {
      final acts = await ref
          .watch(eventShareInstructorProvider)
          .profileOf(eventId);
      final hears = await ref
          .watch(profileAutomationResolverProvider)
          .resolveTranscriptionProfile(subjectId: eventId);
      final ear = hears?.transcriptionProvider;
      final all = <AiConfigInferenceProvider?>[
        acts?.thinkingProvider,
        ear,
        // A second model goes over what one that only hears has heard.
        if (ear != null &&
            routesToSpeechToText(ear, hears!.transcriptionModelId ?? ''))
          hears.transcriptCorrectionRoute?.provider,
      ].nonNulls;
      return (
        canAct: acts != null,
        outside: {
          for (final provider in all)
            if (!ProviderConfig.runsOnThisDevice(provider)) provider.name,
        }.toList(),
      );
    }, name: 'eventShareListenersProvider');

/// Why there is nothing to decide on.
enum EventShareProblem {
  /// No model is set up that can do this.
  noModel,

  /// It was not understood as a change.
  nothing,

  /// The call failed.
  failed,
}

/// Where the user is in changing a summary by what they say.
@immutable
class EventShareDirection {
  const new({
    this.isThinking = false,
    this.rows = const [],
    this.problem,
    this.detail,
    this.earlier = const [],
  });

  final bool isThinking;

  /// What is proposed. Nothing of it is done, and nothing can be shared, before
  /// the user has decided.
  final List<EventShareRow> rows;
  final EventShareProblem? problem;

  /// The provider's own word on a failed call.
  final String? detail;

  /// The choices to go back to, the last one first to go.
  final List<EventShareChoice> earlier;

  bool get isOpen => rows.isNotEmpty;
  Iterable<EventShareRow> get chosen => rows.where((row) => row.isOn);

  /// Whether it can be done as it is: the user still has to say which photo a
  /// change is about, or what of it, or take that change off.
  bool get canApply => chosen.isNotEmpty && !chosen.any((row) => row.isOpen);

  /// [choice] as it will be.
  EventShareChoice over(EventShareChoice choice, EventShareSource source) =>
      applied(choice, chosen.map((row) => row.edit), source);
}

/// Changes what is shared of an event by what the user says or draws, for as
/// long as its sheet is open.
final NotifierProviderFamily<EventShareDirector, EventShareDirection, String>
eventShareDirectorProvider = NotifierProvider.autoDispose
    .family<EventShareDirector, EventShareDirection, String>(
      EventShareDirector.new,
      name: 'eventShareDirectorProvider',
    );

class EventShareDirector extends Notifier<EventShareDirection> {
  new(this.eventId);

  final String eventId;

  /// Counts what was asked: an answer nobody waits for any more is thrown away.
  int _turn = 0;
  bool _isOwn = false;

  @override
  EventShareDirection build() {
    // What the user ticks by hand is not to be lost by going back.
    ref.listen(eventShareChoiceProvider(eventId), (before, now) {
      if (_isOwn || before == null || now == null) return;
      if (before.format == now.format && state.earlier.isNotEmpty) {
        state = EventShareDirection(
          isThinking: state.isThinking,
          rows: state.rows,
        );
      }
    });
    return const EventShareDirection();
  }

  EventShareChoice? get _choice => ref.read(eventShareChoiceProvider(eventId));

  /// Asks what [said] would change. Whether there is anything to decide on.
  Future<bool> propose(String said, EventShareSource source) async {
    final choice = _choice;
    if (choice == null || state.isThinking) return false;
    final turn = ++_turn;
    bool isStale() => !ref.mounted || turn != _turn;
    state = EventShareDirection(isThinking: true, earlier: state.earlier);
    void end({
      List<EventShareRow> rows = const [],
      EventShareProblem? problem,
      String? detail,
    }) => state = EventShareDirection(
      rows: rows,
      problem: problem,
      detail: detail,
      earlier: state.earlier,
    );
    try {
      final edits = await ref
          .read(eventShareInstructorProvider)
          .editsFor(said, eventId: eventId, source: source, choice: choice);
      if (isStale()) return false;
      if (edits == null) {
        end(problem: EventShareProblem.noModel);
        return false;
      }
      // Over what is ticked by now.
      final rows = eventShareRows(edits, choice: _choice!, source: source);
      end(rows: rows, problem: rows.isEmpty ? EventShareProblem.nothing : null);
      return rows.isNotEmpty;
    } on Object catch (error, stackTrace) {
      if (isStale()) return false;
      ref
          .read(domainLoggerProvider)
          .error(
            LogDomain.ai,
            error,
            stackTrace: stackTrace,
            subDomain: 'eventShare',
          );
      end(
        problem: EventShareProblem.failed,
        detail: AiErrorUtils.providerMessage(error),
      );
      return false;
    }
  }

  void _set(int index, EventShareRow row) => state = EventShareDirection(
    rows: [...state.rows]..[index] = row,
    earlier: state.earlier,
  );

  void toggle(int index) => _set(index, state.rows[index].toggled());

  /// Says that the row at [index] is about the photo [id].
  void pick(int index, String id, EventShareSource source) {
    final AskWhichPhoto(:then) = state.rows[index].edit as AskWhichPhoto;
    final found = eventShareRows([then(id)], choice: _choice!, source: source);
    // It can be so already.
    state = EventShareDirection(
      rows: [...state.rows]..replaceRange(index, index + 1, found),
      earlier: state.earlier,
    );
  }

  /// Says what the row at [index] shows of its photo.
  void draw(int index, Rect window) {
    final EventShareRow(:edit, :caution) = state.rows[index];
    _set(
      index,
      EventShareRow((edit as FramePhoto).drawn(window), caution: caution),
    );
  }

  /// Does what is proposed.
  void apply(EventShareSource source) {
    if (state.canApply) change((it) => state.over(it, source));
  }

  /// Leaves everything as it is, or stops waiting for an answer.
  void dismiss() {
    _turn++;
    state = EventShareDirection(earlier: state.earlier);
  }

  /// Changes what is shared in a way that can be taken back.
  void change(EventShareChoice Function(EventShareChoice choice) change) {
    final choice = _choice;
    if (choice == null) return;
    final now = change(choice);
    _share(now);
    state = EventShareDirection(earlier: [...state.earlier, choice]);
  }

  /// Takes back the last change, and the one before it the next time.
  void undo() {
    final before = state.earlier.lastOrNull;
    if (before == null) return;
    _share(before);
    state = EventShareDirection(
      earlier: state.earlier.sublist(0, state.earlier.length - 1),
    );
  }

  void _share(EventShareChoice choice) {
    _isOwn = true;
    ref
        .read(eventShareChoiceProvider(eventId).notifier)
        .change((it) => choice.copyWith(format: it.format));
    _isOwn = false;
  }
}
