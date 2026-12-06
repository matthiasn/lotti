// ignore_for_file: specify_nonobvious_property_types
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/evening_plan.dart';
import 'package:lotti/features/daily_os_next/logic/evening_plan_session.dart';
import 'package:lotti/features/daily_os_next/logic/evening_plan_turn.dart';
import 'package:lotti/features/daily_os_next/services/evening_plan_service.dart';
import 'package:lotti/features/daily_os_next/state/evening_plan_providers.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/utils/file_utils.dart';

/// Why the session could not do what was asked.
enum EveningPlanFailure {
  /// No model is set up to read spoken or typed answers. The cards work.
  noModel,

  /// The model's answer could not be read. The words are still in the field.
  notUnderstood,

  /// A change could not be stored.
  notSaved,
}

/// The planning chat as it stands: the plan, what is known about its day,
/// and the session's own passing state.
@immutable
class EveningPlanChatState {
  const new({
    required this.plan,
    required this.context,
    this.thinking = false,
    this.failure,
    this.reopened,
    this.stopped = false,
    this.capReached = false,
  });

  final EveningPlanData plan;
  final EveningPlanContext context;

  /// A spoken or typed answer is with the model.
  final bool thinking;

  final EveningPlanFailure? failure;

  /// An answered card the user opened again to change.
  final EveningPlanStep? reopened;

  /// The user said to stop for now: the draft is stored and the page leaves.
  final bool stopped;

  /// The session has taken [eveningPlanTurnSoftCap] spoken or typed answers
  /// and asks before taking more.
  final bool capReached;

  /// The card to show open: the one reopened, else the first unanswered.
  EveningPlanStep get step => reopened ?? eveningPlanStep(plan);

  EveningPlanChatState _with({
    EveningPlanData? plan,
    bool? thinking,
    EveningPlanFailure? failure,
    EveningPlanStep? reopened,
    bool? stopped,
    bool? capReached,
  }) => EveningPlanChatState(
    plan: plan ?? this.plan,
    context: context,
    thinking: thinking ?? this.thinking,
    // Not carried over: a failure and a reopened card each last until the
    // next thing happens.
    failure: failure,
    reopened: reopened,
    stopped: stopped ?? this.stopped,
    capReached: capReached ?? this.capReached,
  );
}

/// Runs the planning chat for one plan day. Taps change the plan directly
/// and cost nothing; only a spoken or typed answer asks the model. Every
/// change is stored at once — as the draft while the plan is unconfirmed, as
/// a new confirmed revision after — so leaving at any point loses nothing.
class EveningPlanController extends AsyncNotifier<EveningPlanChatState> {
  new(this.planDate);

  final DateTime planDate;

  late EveningPlanService _service;

  /// The writes in the order they were asked for: a slow one must not land
  /// after the one that replaced it.
  Future<void> _writes = Future.value();

  /// Whether the user asked to go on past the soft cap.
  bool _capLifted = false;

  /// Whether this session saved the plan: every later write is a revision of
  /// it, even one queued while the saving was still under way.
  bool _confirmed = false;

  @override
  Future<EveningPlanChatState> build() async {
    _service = ref.watch(eveningPlanServiceProvider);
    final prompts = ref.watch(eveningPlanPromptsProvider);
    final logger = ref.watch(domainLoggerProvider);
    _confirmed = false;
    var changed = false;
    EveningPlanData? latest;
    listenSelf((_, next) {
      final plan = next.value?.plan;
      if (plan != null && latest != null && plan != latest) changed = true;
      latest = plan ?? latest;
    });
    // A draft the user worked on and left is offered again by a banner.
    // Nothing can wait for it in a dispose: a failure is logged, and the
    // draft itself is already stored.
    ref.onDispose(() {
      final plan = latest;
      if (!changed || plan == null) return;
      prompts
          .onDraftLeft(plan)
          .onError<Object>(
            (error, stackTrace) => logger.error(
              LogDomain.dailyOs,
              error,
              stackTrace: stackTrace,
              subDomain: 'eveningPlan',
              message: 'offering the draft again failed',
            ),
          );
    });
    final session = await _service.open(planDate);
    // The open card is asked at once — a stored draft too, where it was left
    // — and stored with the first change: opening is free.
    return EveningPlanChatState(
      plan: session.plan.askOpenCard(),
      context: session.context,
    );
  }

  /// Leaves the opener for the cards.
  Future<void> skipOpener() => _edit((plan) => plan.copyWith(openerDone: true));

  Future<void> decideCarryOver(
    String id,
    EveningCarryOverDecision decision, {
    DateTime? movedTo,
  }) => _edit(
    (plan) => plan.decideCarryOver(id, decision, movedTo: movedTo),
    // The card stays open until every leftover has its decision.
    keepReopened: true,
  );

  /// Closes a reopened card without a change.
  void closeReopened() {
    final current = state.value;
    if (current != null) state = AsyncData(current._with());
  }

  Future<void> chooseMustDo(EveningPlanItem item) =>
      _edit((plan) => plan.chooseMustDo(item));

  /// Makes something the user typed into a card the must-do.
  Future<void> chooseOwnMustDo(String title) =>
      chooseMustDo(EveningPlanItem(id: uuid.v1(), title: title.trim()));

  /// Adds something the user typed into a card to the candidates and returns
  /// it, for the card to select.
  Future<EveningPlanItem> addCandidate(String title) async {
    final item = EveningPlanItem(id: uuid.v1(), title: title.trim());
    await _edit(
      (plan) => plan.copyWith(candidates: [...plan.candidates, item]),
      keepReopened: true,
    );
    return item;
  }

  Future<void> chooseFurtherItems(List<EveningPlanItem> items) =>
      _edit((plan) => plan.chooseFurtherItems(items));

  Future<void> setEstimate(String itemId, int minutes) => _editItem(
    itemId,
    (item) => item.copyWith(estimateMinutes: minutes),
  );

  /// Sets what the must-do follows and its first step.
  Future<void> setStart({required String cue, required String firstStep}) =>
      _edit((plan) {
        final mustDo = plan.mustDo;
        return mustDo == null
            ? plan
            : plan.updateItem(
                mustDo.copyWith(
                  startCue: cue.trim(),
                  firstStep: firstStep.trim(),
                ),
              );
      });

  Future<void> setOutcome(String itemId, EveningPlanItemOutcome outcome) =>
      _editItem(itemId, (item) => item.copyWith(outcome: outcome));

  Future<void> removeItem(String itemId) =>
      _edit((plan) => plan.removeItem(itemId));

  /// Opens an answered card again — asked at the end of the chat when the
  /// chat never showed it, as for a plan saved by words alone.
  void reopen(EveningPlanStep step) {
    final current = state.value;
    if (current == null) return;
    final plan = current.plan;
    state = AsyncData(
      current._with(
        plan: plan.showsCard(step) ? plan : plan.askCard(step),
        reopened: step,
      ),
    );
  }

  /// Saves the plan: the record, and the task changes its leftovers decided.
  Future<void> confirm() async {
    final current = state.value;
    if (current == null) return;
    await _store(current.plan, confirm: true);
  }

  /// Lets the session take spoken and typed answers past the soft cap.
  void continuePastCap() {
    _capLifted = true;
    final current = state.value;
    if (current != null) state = AsyncData(current._with(capReached: false));
  }

  /// Takes one spoken or typed answer. Returns whether it was taken: when
  /// not, the words are the caller's to keep in the field.
  Future<bool> say(String text) async {
    final current = state.value;
    if (current == null || current.thinking || text.trim().isEmpty) {
      return false;
    }
    if (!_capLifted && current.plan.answersTaken >= eveningPlanTurnSoftCap) {
      state = AsyncData(current._with(capReached: true));
      return false;
    }
    state = AsyncData(current._with(thinking: true));
    final EveningPlanTurnResult result;
    try {
      result = await _service.answer(
        plan: current.plan,
        context: current.context,
        text: text,
      );
    } catch (error, stackTrace) {
      if (!ref.mounted) return false;
      final latest = state.value ?? current;
      final noModel = error is EveningPlanUnavailableException;
      if (!noModel) {
        ref
            .read(domainLoggerProvider)
            .error(
              LogDomain.dailyOs,
              error,
              stackTrace: stackTrace,
              subDomain: 'eveningPlan',
              message: 'planning turn failed',
            );
      }
      state = AsyncData(
        latest._with(
          thinking: false,
          failure: noModel
              ? EveningPlanFailure.noModel
              : EveningPlanFailure.notUnderstood,
          reopened: latest.reopened,
        ),
      );
      return false;
    }
    if (!ref.mounted) return true;
    // A card the agent did not show is asked by the app after its words.
    final next = result.plan.askOpenCard();
    state = AsyncData(
      (state.value ?? current)._with(
        plan: next,
        thinking: false,
        stopped: result.stop,
      ),
    );
    await _store(next, confirm: result.confirm);
    return true;
  }

  Future<void> _editItem(
    String itemId,
    EveningPlanItem Function(EveningPlanItem item) change,
  ) => _edit((plan) {
    for (final item in plan.items) {
      if (item.id == itemId) return plan.updateItem(change(item));
    }
    return plan;
  });

  Future<void> _edit(
    EveningPlanData Function(EveningPlanData plan) change, {
    bool keepReopened = false,
  }) async {
    final current = state.value;
    // The answer on its way was asked about the plan as it stood: a tap
    // made meanwhile would be overwritten by it, so there is none.
    if (current == null || current.thinking) return;
    // The next card is asked by the app itself: a tap costs no model call.
    final next = change(current.plan).askOpenCard();
    // The confirm card is edited in place and closes on Save alone.
    final stays = keepReopened || current.reopened == EveningPlanStep.confirm;
    state = AsyncData(
      current._with(plan: next, reopened: stays ? current.reopened : null),
    );
    if (next != current.plan) await _store(next);
  }

  /// Stores [plan]: a draft as a draft, and a confirmed plan — or one being
  /// confirmed now — as a new confirmed revision.
  Future<void> _store(EveningPlanData plan, {bool confirm = false}) {
    final write = _writes.then((_) async {
      try {
        // A tap made while the plan was being saved was queued as a
        // draft: written as one, it would take the confirmation back.
        if (confirm || plan.isConfirmed || _confirmed) {
          final confirmed = await _service.confirm(plan);
          _confirmed = true;
          final current = state.value;
          // Only the stamp is taken over: a tap made meanwhile stands, and
          // so does a card opened again — Save alone closes that.
          if (ref.mounted && current != null) {
            state = AsyncData(
              current._with(
                plan: current.plan.copyWith(confirmedAt: confirmed.confirmedAt),
                reopened: confirm ? null : current.reopened,
              ),
            );
          }
        } else {
          await _service.save(plan);
        }
      } catch (error, stackTrace) {
        if (!ref.mounted) return;
        ref
            .read(domainLoggerProvider)
            .error(
              LogDomain.dailyOs,
              error,
              stackTrace: stackTrace,
              subDomain: 'eveningPlan',
              message: 'storing the plan failed',
            );
        final current = state.value;
        if (current != null) {
          state = AsyncData(
            current._with(
              failure: EveningPlanFailure.notSaved,
              reopened: current.reopened,
            ),
          );
        }
      }
    });
    _writes = write;
    return write;
  }
}

final eveningPlanControllerProvider = AsyncNotifierProvider.autoDispose
    .family<EveningPlanController, EveningPlanChatState, DateTime>(
      EveningPlanController.new,
      name: 'eveningPlanControllerProvider',
    );
