import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/tunnel_view.dart';
import 'package:lotti/features/agents/query/query_chat_providers.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/ai/repository/ai_config_repository.dart';
import 'package:lotti/features/ai/repository/cloud_inference_repository.dart';
import 'package:lotti/features/ai/util/profile_resolver.dart';
import 'package:lotti/features/documents/state/task_document_providers.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_month.dart';
import 'package:lotti/features/time_tunnel/service/month_biographer.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_year_controller.dart';
import 'package:lotti/providers/agent_repository_providers.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/providers/update_notifications_providers.dart';
import 'package:lotti/services/db_notification.dart';

final monthBiographerProvider = Provider<MonthBiographer>((ref) {
  final notifications = ref.watch(updateNotificationsProvider);
  return MonthBiographer(
    agents: ref.watch(agentServiceProvider),
    repository: ref.watch(agentRepositoryProvider),
    sync: ref.watch(agentSyncServiceProvider),
    documents: ref.watch(taskDocumentRepositoryProvider),
    journal: ref.watch(journalDbProvider),
    access: ref.watch(querySourceAccessProvider),
    timeOf: ref.watch(timeTunnelRepositoryProvider).loadOpenTime,
    inference: ref.watch(cloudInferenceRepositoryProvider),
    resolveProfile: ProfileResolver(
      aiConfigRepository: ref.watch(aiConfigRepositoryProvider),
      domainLogger: ref.watch(domainLoggerProvider),
    ).resolveDefaultProfile,
    logger: ref.watch(domainLoggerProvider),
    onChanged: (agentId) =>
        notifications.notifyUiOnly({agentId, agentNotification}),
  );
}, name: 'monthBiographerProvider');

/// The chapter of a month and the text it shows.
typedef MonthChapter = ({
  TaskDocumentEntry document,
  TaskDocumentVersionEntry version,
});

/// The chapter of a month, or null while it has none. Written here or on
/// another device, it shows at once.
final FutureProviderFamily<MonthChapter?, DateTime> monthChapterProvider =
    FutureProvider.autoDispose.family<MonthChapter?, DateTime>((
      ref,
      month,
    ) async {
      final changes = ref
          .watch(updateNotificationsProvider)
          .updateStream
          .where((ids) => ids.contains(taskDocumentNotification))
          .listen((_) => ref.invalidateSelf());
      ref.onDispose(changes.cancel);
      final documents = ref.watch(taskDocumentRepositoryProvider);
      final document = await documents.chapterOf(tunnelMonthNotesId(month));
      final version = document == null
          ? null
          : await documents.currentVersion(document);
      return version == null ? null : (document: document!, version: version);
    }, name: 'monthChapterProvider');

/// The composer of one month's conversation, and how its last turn went.
@immutable
class MonthBiographerState {
  const new({
    this.draft = '',
    this.isSending = false,
    this.failure,
    this.unsent,
  });

  final String draft;
  final bool isSending;

  /// Why there is no answer. Null while all is well.
  final MonthBiographerException? failure;

  /// The words of a turn that failed before they were stored.
  final String? unsent;
}

/// Keep-alive: what is typed is still there on the way back from another month
/// or another tab.
final NotifierProviderFamily<
  MonthBiographerController,
  MonthBiographerState,
  DateTime
>
monthBiographerControllerProvider =
    NotifierProvider.family<
      MonthBiographerController,
      MonthBiographerState,
      DateTime
    >(
      (_) => MonthBiographerController(),
      name: 'monthBiographerControllerProvider',
    );

class MonthBiographerController extends Notifier<MonthBiographerState> {
  @override
  MonthBiographerState build() => const MonthBiographerState();

  void updateDraft(String value) => state = MonthBiographerState(
    draft: value,
    isSending: state.isSending,
    failure: state.failure,
    unsent: state.unsent,
  );

  /// Lets the biographer begin, unless it did.
  Future<void> open(TunnelMonth month, MonthBiographerWords words) =>
      _run(() => _biographer.open(month, words));

  /// Sends [text]: the draft, or a reply that was tapped.
  Future<void> send(
    TunnelMonth month,
    String text,
    MonthBiographerWords words,
  ) async {
    final said = text.trim();
    if (said.isEmpty) return;
    await _run(
      () => _biographer.say(month, said, words),
      said: said,
    );
  }

  Future<void> retry(TunnelMonth month, MonthBiographerWords words) {
    final messageId = state.failure?.messageId;
    final unsent = state.unsent;
    return messageId != null
        ? _run(() => _biographer.answer(month, messageId, words))
        : unsent != null
        ? send(month, unsent, words)
        : open(month, words);
  }

  MonthBiographer get _biographer => ref.read(monthBiographerProvider);

  Future<void> _run(Future<void> Function() turn, {String? said}) async {
    if (state.isSending) return;
    // The words leave the box as they are sent. Others in there stay.
    state = MonthBiographerState(
      draft: state.draft.trim() == said ? '' : state.draft,
      isSending: true,
    );
    MonthBiographerException? failure;
    try {
      await turn();
    } on MonthBiographerException catch (error) {
      failure = error;
    } on Object catch (error) {
      failure = MonthBiographerException(
        MonthBiographerProblem.failed,
        cause: error,
      );
    }
    final isUnsent = failure != null && failure.messageId == null;
    state = MonthBiographerState(
      // Words that were not stored come back to the box.
      draft: isUnsent && state.draft.isEmpty ? said ?? '' : state.draft,
      failure: failure,
      unsent: isUnsent ? said : null,
    );
  }
}
