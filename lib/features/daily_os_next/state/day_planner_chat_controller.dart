import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/classes/day_agent_identity.dart';
import 'package:lotti/classes/spoken_take.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_planner_chat_service.dart';
import 'package:lotti/features/daily_os_next/agents/state/day_agent_providers.dart'
    show dayPlannerChatServiceProvider;
import 'package:lotti/features/daily_os_next/services/day_recap_keeper.dart';
import 'package:lotti/features/daily_os_next/state/day_agent_provider.dart';
import 'package:lotti/features/daily_os_next/state/evening_plan_prompt_providers.dart';
import 'package:lotti/providers/service_providers.dart'
    show domainLoggerProvider;
import 'package:lotti/services/domain_logging.dart' show LogDomain;

/// The composer of one day's planning chat.
@immutable
class DayPlannerChatState {
  const new({
    this.draft = '',
    this.isSending = false,
    this.failedMessage,
    this.failedMessageId,
    this.failureCause,
  });

  final String draft;
  final bool isSending;

  /// The words of the turn that was not answered, for Retry.
  final String? failedMessage;

  /// The stored turn that was not answered, when it was stored.
  final String? failedMessageId;

  /// What the planner's wake failed on, for the failure label.
  final Object? failureCause;
}

/// Keep-alive per day: a draft survives closing and reopening the chat.
final NotifierProviderFamily<
  DayPlannerChatController,
  DayPlannerChatState,
  DateTime
>
dayPlannerChatControllerProvider =
    NotifierProvider.family<
      DayPlannerChatController,
      DayPlannerChatState,
      DateTime
    >(
      DayPlannerChatController.new,
      name: 'dayPlannerChatControllerProvider',
    );

/// Sends the user's words to the day's planner and keeps what to show
/// while it answers or when it did not.
class DayPlannerChatController extends Notifier<DayPlannerChatState> {
  new(this._day);

  final DateTime _day;

  @override
  DayPlannerChatState build() => const DayPlannerChatState();

  /// What was dictated into the box and not sent yet.
  final List<SpokenTake> _takes = [];

  void updateDraft(String value) {
    // Cleared: nothing of what was dictated into it is going to be sent.
    if (value.trim().isEmpty) {
      ref.read(dayRecapKeeperProvider).discard([..._takes]).ignore();
      _takes.clear();
    }
    // The turn that is being answered goes on while the next words are typed.
    state = DayPlannerChatState(draft: value, isSending: state.isSending);
  }

  /// Words were dictated into the box: [take] goes with them.
  void addTake(SpokenTake take) => _takes.add(take);

  /// Sends the draft.
  Future<void> send() => sendText(state.draft);

  /// Sends [text] — the draft, or words spoken or tapped.
  Future<void> sendText(String text) => _send(text);

  /// Sends [text] once [first] is through, or has failed.
  Future<void> _send(String text, {Future<void> Function()? first}) async {
    final message = text.trim();
    if (state.isSending || message.isEmpty) return;
    final recaps = ref.read(dayRecapKeeperProvider);
    final agentId = perDayAgentIdForDate(_day);
    // This one takes the place of a turn that failed, so nothing said in that
    // one is kept with the answer to this.
    recaps.letGo(agentId).ignore();
    if (message == state.draft.trim()) {
      recaps.hold(agentId, [..._takes]);
      _takes.clear();
    }
    state = _sending(message);
    await _run(
      message,
      null,
      () async {
        if (first != null) {
          try {
            await first();
          } on Object {
            // The words matter more than what goes before them.
          }
        }
        await ref
            .read(dayPlannerChatServiceProvider)
            .send(day: _day, text: message);
      },
    );
  }

  /// Answers the planner's offer for the goal [goalId], once for the day:
  /// [words] go to the planner as the user's own when they took it, and
  /// nothing is sent when they did not. Throws when a "not today" could not
  /// be kept; words that were taken go out either way.
  Future<void> answerGoalOffer(String goalId, {String? words}) {
    Future<void> settle() =>
        ref.read(dayAgentProvider).settleGoalOffer(_day, goalId);
    return words == null ? settle() : _send(words, first: settle);
  }

  /// Answers the turn that failed again, or sends its words once more when
  /// they were never stored.
  Future<void> retry() async {
    final failed = state.failedMessage;
    final messageId = state.failedMessageId;
    if (failed == null || state.isSending) return;
    state = _sending(failed);
    final service = ref.read(dayPlannerChatServiceProvider);
    await _run(
      failed,
      messageId,
      messageId == null
          ? () => service.send(day: _day, text: failed)
          : () async => service.answer(
              day: _day,
              agentId: await service.chatAgentIdFor(_day),
              messageId: messageId,
            ),
    );
  }

  Future<void> _run(
    String message,
    String? messageId,
    Future<void> Function() turn,
  ) async {
    try {
      await turn();
      // What the planner did not keep as a recap of the day. A turn that
      // failed keeps its takes for Retry.
      ref
          .read(dayRecapKeeperProvider)
          .letGo(perDayAgentIdForDate(_day))
          .ignore();
      // Words the box held besides the ones sent stay in it.
      state = DayPlannerChatState(draft: state.draft);
      // The turn may have planned the day: the offer to plan it comes down
      // and the planning goal counts it. Not the turn's failure if it fails.
      ref.read(eveningPlanPromptsProvider).onDayPlanned(_day).ignore();
    } on DayChatTurnException catch (error) {
      _logFailure(error.cause ?? error);
      final stored = error.messageId ?? messageId;
      state = DayPlannerChatState(
        draft: _draftAfterFailure(message, stored: stored),
        failedMessage: message,
        failedMessageId: stored,
        failureCause: error.cause,
      );
    } on Object catch (error) {
      _logFailure(error);
      state = DayPlannerChatState(
        draft: _draftAfterFailure(message, stored: messageId),
        failedMessage: message,
        failedMessageId: messageId,
        failureCause: error,
      );
    }
  }

  /// By type only: an exception's text can hold the user's words.
  void _logFailure(Object error) => ref
      .read(domainLoggerProvider)
      .log(
        LogDomain.agentRuntime,
        'day chat turn failed: ${error.runtimeType}',
        subDomain: 'dayChat',
      );

  /// The words leave the box as they are sent — the thread shows them as
  /// the user's turn, with the planner's dots under it. Other words in the
  /// box, when a tapped reply or Retry sends something else, stay.
  DayPlannerChatState _sending(String message) => DayPlannerChatState(
    draft: state.draft.trim() == message ? '' : state.draft,
    isSending: true,
  );

  /// A stored turn already shows in the thread, so its words stay out of
  /// the box; words that never got stored come back to it, unless the box
  /// holds something else by now.
  String _draftAfterFailure(String message, {required String? stored}) =>
      stored == null && state.draft.isEmpty ? message : state.draft;
}

/// Whether the user opened (true) or closed (false) the day's planning chat;
/// null until they do either, which the day page reads as open wherever the
/// chat docks beside the day and closed where it would cover it. In memory
/// and across days, like the picked plan view: stepping to tomorrow keeps it.
class DayPlannerChatOpen extends Notifier<bool?> {
  @override
  bool? build() => null;

  void open() => state = true;

  void close() => state = false;
}

final NotifierProvider<DayPlannerChatOpen, bool?> dayPlannerChatOpenProvider =
    NotifierProvider<DayPlannerChatOpen, bool?>(DayPlannerChatOpen.new);
